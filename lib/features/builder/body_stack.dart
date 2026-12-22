import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../domain/tags.dart';
import '../../shared/widgets/pose_layer.dart';

/// Sylwetka złożona z pasków zdjęć. Każdy pasek przewija się w bok.
///
/// Pełne zdjęcie bazowe leży pod spodem. Paski rysujemy na całym kadrze,
/// a gesty zbierają przezroczyste [PageView] ułożone nad sekcjami, dzięki
/// czemu długa rzecz może wystawać poza swoją sekcję.
class BodyStack extends ConsumerStatefulWidget {
  const BodyStack({
    super.key,
    required this.template,
    required this.lanes,
    required this.selected,
    required this.locked,
    required this.onSelected,
    required this.onLockToggled,
    required this.onLaneTapped,
  });

  final PoseTemplate template;

  /// Rzeczy każdej sekcji z [bodyLanes], z ustawionym paskiem.
  final Map<Slot, List<Item>> lanes;

  /// Id wybranej rzeczy; brak wpisu oznacza ubranie ze zdjęcia bazowego.
  final Map<Slot, String> selected;
  final Set<Slot> locked;
  final void Function(Slot lane, String? itemId) onSelected;
  final ValueChanged<Slot> onLockToggled;
  final ValueChanged<Slot> onLaneTapped;

  @override
  ConsumerState<BodyStack> createState() => _BodyStackState();
}

class _BodyStackState extends ConsumerState<BodyStack> {
  late final _controllers = {
    for (final lane in bodyLanes)
      lane: PageController(initialPage: _selectedPage(lane)),
  };

  @override
  void didUpdateWidget(BodyStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Wybór mógł przyjść z zewnątrz (losowanie, look), a zmiana listy
    // przesuwa strony. Przy przewijaniu palcem strona już się zgadza.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final lane in bodyLanes) {
        final controller = _controllers[lane]!;
        final page = _selectedPage(lane);
        if (controller.hasClients && controller.page!.round() != page) {
          controller.jumpToPage(page);
        }
      }
    });
  }

  /// 0, gdy nic nie wybrano albo rzeczy już nie ma.
  int _selectedPage(Slot lane) =>
      widget.lanes[lane]!.indexWhere(
        (item) => item.id == widget.selected[lane],
      ) +
      1;

  void _onPageChanged(Slot lane, int page) {
    final id = page == 0 ? null : widget.lanes[lane]![page - 1].id;
    if (id == widget.selected[lane]) return;
    HapticFeedback.selectionClick();
    widget.onSelected(lane, id);
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Warstwa sekcji, która jedzie za jej przewijaniem.
  Widget _scrolling(Slot lane, _Look look, {bool legs = false}) =>
      IgnorePointer(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _controllers[lane],
            _controllers[Slot.top],
          ]),
          builder: (context, _) => Opacity(
            // Spod sukienki nie mogą wystawać spodnie.
            opacity: lane == Slot.bottom && look.cutout
                ? 1 - _dressShare(widget.lanes[Slot.top]!)
                : 1,
            child: _Lane(
              items: widget.lanes[lane]!,
              page: _page(lane),
              layer: (item) =>
                  legs ? look.legs(item) : look.garment(lane, item),
            ),
          ),
        ),
      );

  /// Jaka część sukienki jest już na sylwetce podczas przewijania.
  double _dressShare(List<Item> tops) {
    final page = _page(Slot.top);
    var share = 0.0;
    for (var i = page.floor(); i <= page.ceil(); i++) {
      if (i > 0 && i <= tops.length && _isDress(tops[i - 1])) {
        share += 1 - (page - i).abs();
      }
    }
    return share.clamp(0, 1);
  }

  double _page(Slot lane) {
    final controller = _controllers[lane]!;
    return controller.hasClients && controller.position.haveDimensions
        ? controller.page!
        : controller.initialPage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final look = _Look.watch(ref, widget.template);
    final zones = {
      for (final lane in bodyLanes) lane: laneZone(lane, widget.template.lines),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return Stack(
          fit: StackFit.expand,
          children: [
            look.background(),
            if (look.cutout)
              for (final lane in [Slot.bottom, Slot.top])
                _scrolling(lane, look, legs: true),
            // Wyższa sekcja na wierzchu: bluza zachodzi na spodnie.
            for (final lane in bodyLanes.reversed) ...[
              if (lane == Slot.top) look.head(),
              _scrolling(lane, look),
            ],
            for (final lane in bodyLanes)
              Positioned(
                left: 0,
                right: 0,
                top: zones[lane]!.$1 * height,
                height: (zones[lane]!.$2 - zones[lane]!.$1) * height,
                child: _LaneGestures(
                  label: lane.label,
                  controller: _controllers[lane]!,
                  page: _selectedPage(lane),
                  pages: widget.lanes[lane]!.length + 1,
                  onPageChanged: (page) => _onPageChanged(lane, page),
                  locked: widget.locked.contains(lane),
                  onLockToggled: () => widget.onLockToggled(lane),
                  onTap: () => widget.onLaneTapped(lane),
                ),
              ),
          ],
        );
      },
    );
  }
}

bool _isDress(Item item) =>
    item.slots.contains(Slot.bottom) && item.slots.contains(Slot.top);

/// Nieruchoma sylwetka w wybranych rzeczach.
class BodyPreview extends ConsumerWidget {
  const BodyPreview({
    super.key,
    required this.template,
    required this.items,
    this.cacheWidth,
  });

  final PoseTemplate template;

  /// Brak sekcji oznacza ubranie ze zdjęcia bazowego.
  final Map<Slot, Item> items;

  /// Szerokość zdekodowanych zdjęć; mniejsza oszczędza pamięć na liście.
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = _Look.watch(ref, template, cacheWidth: cacheWidth);
    final top = items[Slot.top];
    final dress = top != null && _isDress(top);
    return Stack(
      fit: StackFit.expand,
      children: [
        look.background(),
        if (look.cutout) ...[
          if (!dress) look.legs(items[Slot.bottom]),
          look.legs(top),
        ],
        for (final lane in bodyLanes.reversed) ...[
          if (lane == Slot.top) look.head(),
          if (!(lane == Slot.bottom && dress && look.cutout))
            look.garment(lane, items[lane]),
        ],
      ],
    );
  }
}

/// Buduje warstwy sylwetki.
///
/// Gdy zdjęcie bazowe ma maskę, wszystko jest wycięte i leży na gładkim tle.
/// Bez niej warstwami są paski zdjęć razem z tłem.
class _Look {
  _Look(this.template, this.photos, this.backdrop, this.cacheWidth);

  factory _Look.watch(
    WidgetRef ref,
    PoseTemplate template, {
    int? cacheWidth,
  }) => _Look(
    template,
    ref.watch(posePhotosProvider).value ?? const {},
    AppColors.of(ref.context).backdrop,
    cacheWidth,
  );

  final PoseTemplate template;
  final Map<String, PosePhoto> photos;
  final Color backdrop;
  final int? cacheWidth;

  PosePhoto? get _base => photos[template.photoPath];

  bool get cutout => _base?.maskPath != null;

  Widget background() => cutout
      ? ColoredBox(color: backdrop)
      : PoseLayer(
          photoPath: template.photoPath,
          top: 0,
          bottom: 1,
          cacheWidth: cacheWidth,
        );

  /// Głowa ze zdjęcia bazowego, wsunięta lekko pod kołnierz.
  Widget head() => cutout
      ? PoseLayer(
          photoPath: template.photoPath,
          maskPath: _base!.maskPath,
          part: PosePart.body,
          top: 0,
          bottom: template.neck + 0.02,
          cacheWidth: cacheWidth,
        )
      : const SizedBox.shrink();

  /// Nogi poniżej krótkiego dołu lub sukienki. Leżą pod butami, żeby było
  /// widać cholewki; długie spodnie zakrywają je całą sekcją.
  Widget legs(Item? item) {
    final photo = photos[item?.photoPath];
    if (item == null ||
        photo?.maskPath == null ||
        !item.slots.contains(Slot.bottom)) {
      return const SizedBox.shrink();
    }
    final placement = placementOf(photo, _base, lane: sectionOf(item));
    final ankles = placement.toPhotoY(template.ankles);
    if (item.cropBottom! > ankles - BodyLines.minGap) {
      return const SizedBox.shrink();
    }
    return PlacedPose(
      placement: placement,
      child: PoseLayer(
        photoPath: item.photoPath,
        maskPath: photo!.maskPath,
        part: PosePart.body,
        top: item.cropBottom!,
        bottom: ankles,
        cacheWidth: cacheWidth,
      ),
    );
  }

  /// Null to ubranie ze zdjęcia bazowego.
  Widget garment(Slot lane, Item? item) {
    final path = item?.photoPath ?? template.photoPath;
    final zone = laneZone(lane, template.lines);
    final photo = photos[path];
    final maskPath = cutout ? photo?.maskPath : null;
    PoseLayer layer(PosePart part, double top, double bottom) => PoseLayer(
      photoPath: path,
      maskPath: maskPath,
      part: part,
      top: top,
      bottom: bottom,
      cacheWidth: cacheWidth,
    );
    final top = item?.cropTop ?? zone.$1;
    final bottom = item?.cropBottom ?? zone.$2;
    return PlacedPose(
      placement: placementOf(
        photo,
        _base,
        lane: item == null ? null : sectionOf(item),
      ),
      child: lane == Slot.top
          ? Stack(
              fit: StackFit.expand,
              children: [
                layer(PosePart.person, top, bottom),
                // Rękawy i dłonie należą do góry także poniżej pasa.
                if (maskPath != null) layer(PosePart.arms, top, 1),
              ],
            )
          : layer(PosePart.body, top, bottom),
    );
  }
}

/// Strona 0 to ubranie ze zdjęcia bazowego, dalej kolejne rzeczy.
class _Lane extends StatelessWidget {
  const _Lane({required this.items, required this.page, required this.layer});

  final List<Item> items;
  final double page;

  /// Buduje warstwę rzeczy; null to ubranie ze zdjęcia bazowego.
  final Widget Function(Item?) layer;

  @override
  Widget build(BuildContext context) {
    final current = page.round();
    return Stack(
      fit: StackFit.expand,
      children: [
        // Sąsiednie strony są gotowe, zanim zacznie się przewijanie.
        for (var i = current - 1; i <= current + 1; i++)
          if (i >= 0 && i <= items.length)
            FractionalTranslation(
              key: ValueKey(i == 0 ? 'base' : items[i - 1].id),
              translation: Offset(i - page, 0),
              child: layer(i == 0 ? null : items[i - 1]),
            ),
      ],
    );
  }
}

class _LaneGestures extends StatefulWidget {
  const _LaneGestures({
    required this.label,
    required this.controller,
    required this.page,
    required this.pages,
    required this.onPageChanged,
    required this.locked,
    required this.onLockToggled,
    required this.onTap,
  });

  final String label;
  final PageController controller;
  final int page;
  final int pages;
  final ValueChanged<int> onPageChanged;
  final bool locked;
  final VoidCallback onLockToggled;
  final VoidCallback onTap;

  @override
  State<_LaneGestures> createState() => _LaneGesturesState();
}

class _LaneGesturesState extends State<_LaneGestures> {
  final _lockKey = GlobalKey();

  bool _hitsLock(Offset position) {
    final box = _lockKey.currentContext?.findRenderObject() as RenderBox?;
    return box != null &&
        (Offset.zero & box.size).contains(box.globalToLocal(position));
  }

  String _value(int page) =>
      page == 0 ? 'Zdjęcie bazowe' : '$page z ${widget.pages - 1}';

  void _go(int page) => widget.controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final hasNext = page < widget.pages - 1;
    final hasPrevious = page > 0;
    final colors = AppColors.of(context);
    final foreground = widget.locked ? colors.onAccent : Colors.white;
    return Stack(
      fit: StackFit.expand,
      children: [
        Semantics(
          container: true,
          label: widget.label,
          value: _value(page),
          increasedValue: hasNext ? _value(page + 1) : null,
          decreasedValue: hasPrevious ? _value(page - 1) : null,
          onIncrease: hasNext ? () => _go(page + 1) : null,
          onDecrease: hasPrevious ? () => _go(page - 1) : null,
          onTap: widget.onTap,
          onTapHint: 'pokaż wszystkie',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // Etykieta z kłódką nie zbiera dotyku sama, bo blokowałaby
            // przewijanie zaczęte na niej.
            onTapUp: (details) {
              if (_hitsLock(details.globalPosition)) {
                HapticFeedback.selectionClick();
                widget.onLockToggled();
              } else {
                widget.onTap();
              }
            },
            child: PageView.builder(
              controller: widget.controller,
              itemCount: widget.pages,
              onPageChanged: widget.onPageChanged,
              itemBuilder: (context, index) => const SizedBox.expand(),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: Semantics(
            button: true,
            enabled: true,
            toggled: widget.locked,
            label: 'Blokada losowania: ${widget.label}',
            excludeSemantics: true,
            onTap: widget.onLockToggled,
            child: IgnorePointer(
              child: Padding(
                key: _lockKey,
                // Większe pole dotyku niż sama etykieta.
                padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: widget.locked ? colors.accent : Colors.black54,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        Icon(
                          widget.locked ? Icons.lock : Icons.lock_open,
                          size: 14,
                          color: foreground,
                        ),
                        Text(
                          '${widget.label.toUpperCase()} $page/${widget.pages - 1}',
                          textScaler: TextScaler.noScaling,
                          style: AppTypography.label.copyWith(
                            color: foreground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
