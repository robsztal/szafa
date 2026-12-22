import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../domain/item_tags.dart';
import '../../domain/tags.dart';
import '../../shared/widgets/pose_strip.dart';
import '../../shared/widgets/tag_group.dart';

/// Tagi rzeczy z jednego zdjęcia. Styl i pora roku są wspólne, kolor osobny
/// i podpowiedziany ze zdjęcia.
///
/// Wszystko jest opcjonalne. Zwraca true po zapisaniu.
class TagsScreen extends ConsumerStatefulWidget {
  const TagsScreen({
    super.key,
    required this.photoPath,
    required this.lines,
    required this.pieces,
  });

  final String photoPath;
  final BodyLines lines;
  final Set<Piece> pieces;

  @override
  ConsumerState<TagsScreen> createState() => _TagsScreenState();
}

class _TagsScreenState extends ConsumerState<TagsScreen> {
  Set<Style> _styles = const {};
  Set<Season> _seasons = const {};
  final _colors = <Piece, Set<ItemColor>>{};
  bool _saving = false;
  bool _failed = false;
  bool _suggested = false;

  @override
  void initState() {
    super.initState();
    unawaited(_suggestColors());
  }

  Future<void> _suggestColors() async {
    final suggested = await ref
        .read(colorSuggesterProvider)
        .suggest(widget.photoPath, widget.lines, widget.pieces);
    if (!mounted) return;
    setState(() {
      for (final MapEntry(key: piece, value: colors) in suggested.entries) {
        // Wybór użytkownika ma pierwszeństwo.
        if (colors.isEmpty || _colors.containsKey(piece)) continue;
        _colors[piece] = colors;
        _suggested = true;
      }
    });
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref.read(itemsRepositoryProvider).addFromPose(
        widget.photoPath,
        widget.lines,
        {
          for (final piece in widget.pieces)
            piece: ItemTags(
              styles: _styles,
              seasons: _seasons,
              colors: _colors[piece] ?? const {},
            ),
        },
      );
      if (mounted) Navigator.of(context).pop(true);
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

    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Row(
                children: [
                  const SizedBox(width: 8),
                  BackButton(
                    onPressed: _saving
                        ? null
                        : () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        _suggested
                            ? 'Kolory są podpowiedziane ze zdjęcia. Popraw je, '
                                  'jeśli trzeba.'
                            : 'Tagi ułatwią szukanie. Możesz je pominąć.',
                        style: AppTypography.body.copyWith(color: colors.ink),
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  children: [
                    for (final piece in Piece.values)
                      if (widget.pieces.contains(piece))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 72,
                                  height: 96,
                                  color: colors.surface,
                                  child: PoseStrip(
                                    file: File(widget.photoPath),
                                    top: piece.start(widget.lines),
                                    bottom: piece.end(widget.lines),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: ColorGroup(
                                  title: piece.label,
                                  selected: _colors[piece] ?? const {},
                                  onChanged: (value) =>
                                      setState(() => _colors[piece] = value),
                                ),
                              ),
                            ],
                          ),
                        ),
                    TagGroup(
                      title: 'Styl',
                      values: Style.values,
                      selected: _styles,
                      label: (style) => style.label,
                      onChanged: (value) => setState(() => _styles = value),
                    ),
                    const SizedBox(height: 24),
                    TagGroup(
                      title: 'Pora roku',
                      values: Season.values,
                      selected: _seasons,
                      label: (season) => season.label,
                      onChanged: (value) => setState(() => _seasons = value),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  children: [
                    if (_failed)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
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
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        child: Text(_saving ? 'Zapisuję…' : 'Dodaj do szafy'),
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
