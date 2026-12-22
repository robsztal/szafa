import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/mirror_photo.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';

/// Podgląd zdjęcia z lustra po odwróceniu i odbiciu wolnej ręki.
///
/// Zwraca ścieżkę wybranej wersji albo null.
class MirrorScreen extends ConsumerStatefulWidget {
  const MirrorScreen({super.key, required this.photoPath});

  final String photoPath;

  @override
  ConsumerState<MirrorScreen> createState() => _MirrorScreenState();
}

class _MirrorScreenState extends ConsumerState<MirrorScreen> {
  MirrorPhoto? _photo;
  bool _failed = false;
  bool _reflect = true;

  @override
  void initState() {
    super.initState();
    unawaited(_process());
  }

  Future<void> _process() async {
    MirrorPhoto? photo;
    try {
      photo = await ref.read(mirrorProcessorProvider).process(widget.photoPath);
    } on Exception catch (error) {
      debugPrint('Zdjęcie z lustra: $error');
    }
    if (!mounted) return;
    setState(() {
      _photo = photo;
      _failed = photo == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final body = AppTypography.body.copyWith(color: colors.ink);
    final photo = _photo;
    final repaired = photo?.repaired;
    final shown = _reflect && repaired != null ? repaired : photo?.flipped;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 8),
                const CloseButton(),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      repaired == null
                          ? 'Zdjęcie z lustra'
                          : 'Ręka z telefonem zastąpiona odbiciem drugiej.',
                      style: body,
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
                    child: ColoredBox(
                      color: colors.surface,
                      child: shown != null
                          ? Image.file(
                              File(shown),
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              semanticLabel: 'Zdjęcie po odwróceniu',
                            )
                          : Center(
                              child: _failed
                                  ? Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Text(
                                        'Nie udało się przygotować zdjęcia. '
                                        'Zamknij i spróbuj ponownie.',
                                        textAlign: TextAlign.center,
                                        style: body,
                                      ),
                                    )
                                  : const CircularProgressIndicator(
                                      semanticsLabel: 'Przygotowuję zdjęcie',
                                    ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Column(
                children: [
                  if (photo?.hint case final hint?)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(hint.message, style: body),
                      ),
                    ),
                  if (repaired != null)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text('Odbij rękę', style: body),
                      value: _reflect,
                      onChanged: (value) => setState(() => _reflect = value),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: shown == null
                          ? null
                          : () => Navigator.of(context).pop(shown),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: const Text('Dalej'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
