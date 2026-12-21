import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

/// Pozioma linia na zdjęciu; pozycje to ułamki wysokości kadru.
class EditorLine {
  const EditorLine(this.label, this.position, this.onMoveTo);

  final String label;
  final double position;
  final ValueChanged<double> onMoveTo;
}

/// Zdjęcie sylwetki z przesuwanymi liniami.
class LinesEditor extends StatelessWidget {
  const LinesEditor({
    super.key,
    required this.photo,
    required this.lines,
    this.dimmed = const [],
  });

  final File photo;
  final List<EditorLine> lines;

  /// Przyciemnione pasy (od, do).
  final List<(double, double)> dimmed;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final height = constraints.maxHeight;
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.file(photo, fit: BoxFit.cover, semanticLabel: 'Zdjęcie'),
          for (final (start, end) in dimmed)
            Positioned(
              left: 0,
              right: 0,
              top: start * height,
              height: (end - start) * height,
              child: const ColoredBox(color: Colors.black54),
            ),
          for (final line in lines)
            Positioned(
              left: 0,
              right: 0,
              top: line.position * height - 22,
              height: 44,
              child: _LineHandle(
                label: line.label,
                position: line.position,
                frameHeight: height,
                onMove: (delta) => line.onMoveTo(line.position + delta),
              ),
            ),
        ],
      );
    },
  );
}

class _LineHandle extends StatelessWidget {
  const _LineHandle({
    required this.label,
    required this.position,
    required this.onMove,
    required this.frameHeight,
  });

  final String label;
  final double position;
  final double frameHeight;

  /// Przesunięcie jako ułamek wysokości kadru.
  final ValueChanged<double> onMove;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Semantics(
      container: true,
      label: 'Linia: $label',
      value: '${(position * 100).round()}%',
      increasedValue: '${(position * 100).round() + 1}%',
      decreasedValue: '${(position * 100).round() - 1}%',
      onIncrease: () => onMove(0.01),
      onDecrease: () => onMove(-0.01),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (d) => onMove(d.delta.dy / frameHeight),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(height: 2, color: colors.accent),
            Positioned(
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colors.accent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  label.toUpperCase(),
                  textScaler: TextScaler.noScaling,
                  style: AppTypography.label.copyWith(color: colors.onAccent),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
