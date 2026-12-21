import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import 'item_form_sheet.dart';
import 'photo_source.dart';

/// Aparat: zdjęcie lub galeria → przycięcie → formularz tagów.
///
/// Po zapisie zostajemy tutaj, żeby dodać kolejną rzecz.
class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key});

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen>
    with WidgetsBindingObserver {
  CameraController? _camera;
  String? _cameraProblem;
  bool _starting = false;
  bool _busy = false;
  int _added = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_startCamera());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_camera?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        // W tle system i tak zabiera aparat.
        final camera = _camera;
        if (camera == null) return;
        setState(() => _camera = null);
        unawaited(camera.dispose());
      case AppLifecycleState.resumed:
        // Także po powrocie z Ustawień, gdzie można było dać dostęp.
        if (_camera == null) unawaited(_startCamera());
      case _:
        break;
    }
  }

  Future<void> _startCamera() async {
    if (_starting) return;
    _starting = true;
    CameraController? camera;
    String? problem;
    try {
      final cameras = await ref.read(availableCamerasProvider)();
      if (cameras.isEmpty) {
        problem = 'Aparat jest niedostępny. Wybierz zdjęcie z galerii.';
      } else {
        camera = CameraController(
          cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.back,
            orElse: () => cameras.first,
          ),
          ResolutionPreset.veryHigh,
          enableAudio: false,
        );
        await camera.initialize();
      }
    } on Exception catch (error) {
      unawaited(camera?.dispose());
      camera = null;
      final denied =
          error is CameraException && error.code.startsWith('CameraAccess');
      problem = denied
          ? 'Brak dostępu do aparatu. Włącz go w Ustawieniach telefonu '
                'albo wybierz zdjęcie z galerii.'
          : 'Nie udało się uruchomić aparatu. Wybierz zdjęcie z galerii.';
    } finally {
      _starting = false;
    }
    if (!mounted) {
      unawaited(camera?.dispose());
      return;
    }
    setState(() {
      _camera = camera;
      _cameraProblem = problem;
    });
  }

  Future<String?> _takePhoto() async {
    final photo = await _camera!.takePicture();
    unawaited(HapticFeedback.lightImpact());
    return photo.path;
  }

  Future<void> _addFrom(Future<String?> Function() getPhoto) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final original = await getPhoto();
      if (original == null) return;
      final cropped = await ref.read(photoSourceProvider).crop(original);
      if (cropped == null || !mounted) return;
      final saved = await showItemFormSheet(context, photoPath: cropped);
      if (saved && mounted) setState(() => _added++);
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nie udało się wczytać zdjęcia. Spróbuj ponownie.'),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final camera = _camera;
    final problem = _cameraProblem;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const CloseButton(),
                  if (_added > 0)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        'DODANO: $_added',
                        style: AppTypography.label.copyWith(color: colors.ink),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                child: camera != null
                    ? CameraPreview(camera)
                    : problem != null
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          problem,
                          textAlign: TextAlign.center,
                          style: AppTypography.body.copyWith(color: colors.ink),
                        ),
                      )
                    : const CircularProgressIndicator(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                children: [
                  Expanded(
                    child: Center(
                      child: IconButton(
                        tooltip: 'Wybierz z galerii',
                        iconSize: 28,
                        onPressed: _busy
                            ? null
                            : () => _addFrom(
                                ref.read(photoSourceProvider).pickFromGallery,
                              ),
                        icon: const Icon(Icons.photo_library_outlined),
                      ),
                    ),
                  ),
                  _ShutterButton(
                    onPressed: camera == null || _busy
                        ? null
                        : () => _addFrom(_takePhoto),
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return IconButton.filled(
      tooltip: 'Zrób zdjęcie',
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: colors.accent,
        foregroundColor: colors.onAccent,
        disabledBackgroundColor: colors.line,
        disabledForegroundColor: colors.muted,
        fixedSize: const Size.square(72),
      ),
      icon: const Icon(Icons.photo_camera_outlined, size: 28),
    );
  }
}
