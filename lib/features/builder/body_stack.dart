import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/images.dart';
import '../../data/providers.dart';
import '../../domain/tags.dart';

/// Sylwetka złożona z pasków zdjęć. Każdy pasek przewija się w bok.
///
/// Pełne zdjęcie bazowe leży pod spodem. Paski rysujemy na całym kadrze,
/// a gesty zbierają przezroczyste [PageView] ułożone nad sekcjami, dzięki
/// czemu długa rzecz może wystawać poza swoją sekcję.
class BodyStack extends ConsumerStatefulWidget {
  const BodyStack({super.key, required this.template, required this.items});

  final PoseTemplate template;

  /// Tylko rzeczy ze zdjęć sylwetki (z ustawionym paskiem).
  final List<Item> items;

  @override
  ConsumerState<BodyStack> createState() => _BodyStackState();
}

class _BodyStackState extends ConsumerState<BodyStack> {
  static const _lanes = [Slot.top, Slot.bottom, Slot.feet];

  final _controllers = {for (final lane in _lanes) lane: PageController()};

  /// Id wybranej rzeczy; brak wpisu oznacza ubranie ze zdjęcia bazowego.
  final _selected = <Slot, String>{};

  @override
  void didUpdateWidget(BodyStack oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.items, widget.items)) return;
    // Dodanie lub archiwizacja przesuwa strony, a wybór ma zostać ten sam.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final lane in _lanes) {
        final controller = _controllers[lane]!;
        final page = _selectedPage(lane);
        if (page == 0) _selected.remove(lane);
        if (controller.hasClients && controller.page != page) {
          controller.jumpToPage(page);
        }
      }
      setState(() {});
    });
  }

  /// 0, gdy nic nie wybrano albo rzeczy już nie ma.
  int _selectedPage(Slot lane) =>
      _itemsIn(lane).indexWhere((item) => item.id == _selected[lane]) + 1;

  void _onPageChanged(Slot lane, int page) {
    final id = page == 0 ? null : _itemsIn(lane)[page - 1].id;
    if (id == _selected[lane]) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (id == null) {
        _selected.remove(lane);
      } else {
        _selected[lane] = id;
      }
    });
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Sukienka (góra + dół) przewija się razem z górą.
  List<Item> _itemsIn(Slot lane) =>
      widget.items.where((i) => i.slots.first == lane).toList();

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
    final byLane = {for (final lane in _lanes) lane: _itemsIn(lane)};
    final zones = {
      Slot.top: (template.neck, template.waist),
      Slot.bottom: (template.waist, template.ankles),
      Slot.feet: (template.ankles, 1.0),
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
            for (final lane in _lanes.reversed)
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
            for (final lane in _lanes)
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
                ),
              ),
          ],
        );
      },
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
  const _Strip(this.images, this.photoPath, this.top, this.bottom);

  static const _feather = 0.012;

  final ImageStore images;
  final String photoPath;
  final double top;
  final double bottom;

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
        gaplessPlayback: true,
        excludeFromSemantics: true,
      ),
    );
  }
}

class _LaneGestures extends StatelessWidget {
  const _LaneGestures({
    required this.label,
    required this.controller,
    required this.page,
    required this.pages,
    required this.onPageChanged,
  });

  final String label;
  final PageController controller;
  final int page;
  final int pages;
  final ValueChanged<int> onPageChanged;

  String _value(int page) =>
      page == 0 ? 'Zdjęcie bazowe' : '$page z ${pages - 1}';

  void _go(int page) => controller.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final hasNext = page < pages - 1;
    final hasPrevious = page > 0;
    return Semantics(
      container: true,
      label: label,
      value: _value(page),
      increasedValue: hasNext ? _value(page + 1) : null,
      decreasedValue: hasPrevious ? _value(page - 1) : null,
      onIncrease: hasNext ? () => _go(page + 1) : null,
      onDecrease: hasPrevious ? () => _go(page - 1) : null,
      excludeSemantics: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: controller,
            itemCount: pages,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) => const SizedBox.expand(),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IgnorePointer(
              child: Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${label.toUpperCase()} $page/${pages - 1}',
                  textScaler: TextScaler.noScaling,
                  style: AppTypography.label.copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
