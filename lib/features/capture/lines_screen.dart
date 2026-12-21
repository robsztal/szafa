import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../shared/widgets/tag_chip.dart';

/// Linie podziału na zdjęciu sylwetki i wybór rzeczy do zapisania.
///
/// Zwraca liczbę zapisanych rzeczy (0 dla zdjęcia bazowego) albo null.
class LinesScreen extends ConsumerStatefulWidget {
  const LinesScreen({
    super.key,
    required this.photoPath,
    required this.isBase,
    required this.initialLines,
  });

  final String photoPath;
  final bool isBase;
  final BodyLines initialLines;

  @override
  ConsumerState<LinesScreen> createState() => _LinesScreenState();
}

class _LinesScreenState extends ConsumerState<LinesScreen> {
  late BodyLines _lines = widget.initialLines;
  final _pieces = <Piece>{};
  bool _saving = false;
  bool _failed = false;

  void _toggle(Piece piece) => setState(() {
    if (_pieces.remove(piece)) return;
    // Sukienka zajmuje górę i dół, więc wyklucza je osobno.
    if (piece == Piece.onePiece) {
      _pieces.removeAll([Piece.top, Piece.bottom]);
    } else if (piece != Piece.feet) {
      _pieces.remove(Piece.onePiece);
    }
    _pieces.add(piece);
  });

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    final repository = ref.read(itemsRepositoryProvider);
    try {
      if (widget.isBase) {
        await repository.saveTemplate(widget.photoPath, _lines);
      } else {
        await repository.addFromPose(widget.photoPath, _lines, _pieces);
      }
      if (mounted) Navigator.of(context).pop(_pieces.length);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final canSave = !_saving && (widget.isBase || _pieces.isNotEmpty);

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  CloseButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        widget.isBase
                            ? 'Ustaw linie na szyi, w pasie i przy kostkach.'
                            : 'Co zapisać? Popraw linie, jeśli trzeba.',
                        style: AppTypography.body.copyWith(color: colors.ink),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: poseAspectRatio,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: _LinesEditor(
                        photo: File(widget.photoPath),
                        lines: _lines,
                        pieces: widget.isBase ? null : _pieces,
                        onChanged: (lines) => setState(() => _lines = lines),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  children: [
                    if (!widget.isBase)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final piece in Piece.values)
                            TagChip(
                              label: piece.label,
                              selected: _pieces.contains(piece),
                              onTap: () => _toggle(piece),
                            ),
                        ],
                      ),
                    if (_failed)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            'Nie udało się zapisać. Spróbuj ponownie.',
                            style: AppTypography.body.copyWith(
                              color: colors.ink,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: canSave ? _save : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: Text(
                          _saving
                              ? 'Zapisuję…'
                              : widget.isBase
                              ? 'Ustaw jako bazę'
                              : _pieces.isEmpty
                              ? 'Wybierz, co zapisać'
                              : 'Dodaj do szafy',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinesEditor extends StatelessWidget {
  const _LinesEditor({
    required this.photo,
    required this.lines,
    required this.pieces,
    required this.onChanged,
  });

  final File photo;
  final BodyLines lines;

  /// Wybrane fragmenty; reszta jest przyciemniona. Null: bez wyboru.
  final Set<Piece>? pieces;
  final ValueChanged<BodyLines> onChanged;

  @override
  Widget build(BuildContext context) {
    final bounds = [0.0, lines.neck, lines.waist, lines.ankles, 1.0];
    bool included(double start) =>
        pieces == null ||
        pieces!.isEmpty ||
        pieces!.any((p) => start >= p.start(lines) && start < p.end(lines));

    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;

        Widget line(String label, double y, BodyLines Function(double) move) =>
            Positioned(
              left: 0,
              right: 0,
              top: y * height - 22,
              height: 44,
              child: _LineHandle(
                label: label,
                position: y,
                onMove: (delta) => onChanged(move(y + delta)),
                frameHeight: height,
              ),
            );

        return Stack(
          fit: StackFit.expand,
          children: [
            Image.file(photo, fit: BoxFit.cover, semanticLabel: 'Zdjęcie'),
            for (var i = 0; i < bounds.length - 1; i++)
              if (!included(bounds[i]))
                Positioned(
                  left: 0,
                  right: 0,
                  top: bounds[i] * height,
                  height: (bounds[i + 1] - bounds[i]) * height,
                  child: const ColoredBox(color: Colors.black54),
                ),
            line('Szyja', lines.neck, lines.moveNeck),
            line('Pas', lines.waist, lines.moveWaist),
            line('Kostki', lines.ankles, lines.moveAnkles),
          ],
        );
      },
    );
  }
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
