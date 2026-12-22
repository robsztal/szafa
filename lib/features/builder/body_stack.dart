import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/images.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../domain/tags.dart';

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

  double _page(Slot lane) {
    final controller = _controllers[lane]!;
    return controller.hasClients && controller.position.haveDimensions
        ? controller.page!
        : controller.initialPage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final images = ref.watch(imageStoreProvider);
    final template = widget.template;
    final byLane = widget.lanes;
    final zones = {
      for (final lane in bodyLanes) lane: laneZone(lane, template.lines),
    };

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return Stack(
          fit: StackFit.expand,
          children: [
            Image.file(
              images.file(template.photoPath),
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
            // Wyższa sekcja na wierzchu: bluza zachodzi na spodnie.
            for (final lane in bodyLanes.reversed)
              IgnorePointer(
                child: AnimatedBuilder(
                  animation: _controllers[lane]!,
                  builder: (context, _) => _Lane(
                    zone: zones[lane]!,
                    template: template,
                    items: byLane[lane]!,
                    page: _page(lane),
                    images: images,
                  ),
                ),
              ),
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
                  pages: byLane[lane]!.length + 1,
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
    final images = ref.watch(imageStoreProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(
          images.file(template.photoPath),
          fit: BoxFit.cover,
          cacheWidth: cacheWidth,
          excludeFromSemantics: true,
        ),
        for (final lane in bodyLanes.reversed)
          if (items[lane] case final item?)
            _Strip(
              images,
              item.photoPath,
              item.cropTop!,
              item.cropBottom!,
              cacheWidth: cacheWidth,
            )
          else
            _Strip(
              images,
              template.photoPath,
              laneZone(lane, template.lines).$1,
              laneZone(lane, template.lines).$2,
              cacheWidth: cacheWidth,
            ),
      ],
    );
  }
}

/// Strona 0 to ubranie ze zdjęcia bazowego, dalej kolejne rzeczy.
class _Lane extends StatelessWidget {
  const _Lane({
    required this.zone,
    required this.template,
    required this.items,
    required this.page,
    required this.images,
  });

  final (double, double) zone;
  final PoseTemplate template;
  final List<Item> items;
  final double page;
  final ImageStore images;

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
              child: i == 0
                  ? _Strip(images, template.photoPath, zone.$1, zone.$2)
                  : _Strip(
                      images,
                      items[i - 1].photoPath,
                      items[i - 1].cropTop!,
                      items[i - 1].cropBottom!,
                    ),
            ),
      ],
    );
  }
}

/// Pasek zdjęcia w swoim miejscu kadru, z miękkimi krawędziami.
class _Strip extends StatelessWidget {
  const _Strip(
    this.images,
    this.photoPath,
    this.top,
    this.bottom, {
    this.cacheWidth,
  });

  static const _feather = 0.012;

  final ImageStore images;
  final String photoPath;
  final double top;
  final double bottom;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context) {
    final toEdge = bottom >= 1;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.transparent,
          Colors.black,
          Colors.black,
          toEdge ? Colors.black : Colors.transparent,
        ],
        // Pasek zaczyna się trochę wyżej, żeby pod wygaszonym dołem sekcji
        // nad nim było już właściwe ubranie, a nie zdjęcie bazowe.
        stops: [
          top - 2 * _feather,
          top - _feather,
          toEdge ? 1 : bottom - _feather,
          toEdge ? 1 : bottom,
        ],
      ).createShader(rect),
      child: Image.file(
        images.file(photoPath),
        fit: BoxFit.cover,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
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
