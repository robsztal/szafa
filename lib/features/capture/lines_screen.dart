import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../domain/pose.dart';
import '../../domain/tags.dart';
import '../../shared/widgets/lines_editor.dart';
import '../../shared/widgets/tag_chip.dart';
import 'tags_screen.dart';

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

  /// Po ręcznym ruchu linii propozycja z pozy już niczego nie zmienia.
  bool _touched = false;

  @override
  void initState() {
    super.initState();
    unawaited(_suggestLines());
  }

  Future<void> _suggestLines() async {
    final analysis = await ref
        .read(poseAnalyzerProvider)
        .analyze(widget.photoPath);
    if (analysis == null || _touched || !mounted) return;
    final BodyLines? lines;
    if (widget.isBase) {
      lines = linesFromJoints(analysis.joints);
    } else {
      // Te same miejsca na ciele, co na zdjęciu bazowym.
      final base = ref.read(templateProvider).value;
      final basePhoto = ref.read(posePhotosProvider).value?[base?.photoPath];
      if (basePhoto == null) {
        lines = null;
      } else if (isMirrorPhoto(widget.photoPath) ||
          isMirrorPhoto(basePhoto.path)) {
        Placement section(Slot lane) =>
            alignSection(analysis.joints, basePhoto.pose, lane);
        final initial = widget.initialLines;
        lines = BodyLines.ordered(
          neck: section(Slot.top).toPhotoY(initial.neck),
          waist: section(Slot.top).toPhotoY(initial.waist),
          ankles: section(Slot.feet).toPhotoY(initial.ankles),
        );
      } else {
        lines = alignPose(
          analysis.joints,
          basePhoto.pose,
        ).linesOnPhoto(widget.initialLines);
      }
    }
    if (lines case final lines?) setState(() => _lines = lines);
  }

  void _move(BodyLines lines) => setState(() {
    _touched = true;
    _lines = lines;
  });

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

  /// Fragmenty, które nie trafią do szafy.
  List<(double, double)> get _dimmed {
    if (_pieces.isEmpty) return const [];
    final bounds = [0.0, _lines.neck, _lines.waist, _lines.ankles, 1.0];
    return [
      for (var i = 0; i < bounds.length - 1; i++)
        if (!_pieces.any(
          (p) => bounds[i] >= p.start(_lines) && bounds[i] < p.end(_lines),
        ))
          (bounds[i], bounds[i + 1]),
    ];
  }

  Future<void> _next() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) => TagsScreen(
          photoPath: widget.photoPath,
          lines: _lines,
          pieces: _pieces,
        ),
      ),
    );
    if ((saved ?? false) && mounted) {
      Navigator.of(context).pop(_pieces.length);
    }
  }

  Future<void> _saveBase() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref
          .read(itemsRepositoryProvider)
          .saveTemplate(widget.photoPath, _lines);
      if (mounted) Navigator.of(context).pop(0);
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
    final canContinue = !_saving && (widget.isBase || _pieces.isNotEmpty);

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
                      child: LinesEditor(
                        photo: File(widget.photoPath),
                        lines: [
                          EditorLine(
                            'Szyja',
                            _lines.neck,
                            (y) => _move(_lines.moveNeck(y)),
                          ),
                          EditorLine(
                            'Pas',
                            _lines.waist,
                            (y) => _move(_lines.moveWaist(y)),
                          ),
                          EditorLine(
                            'Kostki',
                            _lines.ankles,
                            (y) => _move(_lines.moveAnkles(y)),
                          ),
                        ],
                        dimmed: _dimmed,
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
                        onPressed: canContinue
                            ? (widget.isBase ? _saveBase : _next)
                            : null,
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
                              : 'Dalej',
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
