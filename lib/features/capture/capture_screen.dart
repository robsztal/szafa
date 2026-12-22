import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../shared/widgets/tag_chip.dart';
import 'lines_screen.dart';
import 'mirror_screen.dart';
import 'photo_source.dart';
import 'pose_guide.dart';

/// Aparat sylwetki. Pierwsze zdjęcie staje się bazowe, a każde następne
/// robi się z półprzezroczystą nakładką, żeby stanąć w tej samej pozie.
class CaptureScreen extends ConsumerStatefulWidget {
  const CaptureScreen({super.key, this.retakeBase = false});

  final bool retakeBase;

  @override
  ConsumerState<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends ConsumerState<CaptureScreen>
    with WidgetsBindingObserver {
  static const _delays = [10, 3, 0];

  List<CameraDescription> _cameras = const [];
  var _direction = CameraLensDirection.back;
  CameraController? _camera;
  String? _cameraProblem;
  bool _starting = false;

  int _delay = _delays.first;

  /// Zdjęcie własnego odbicia: tylny aparat, telefon w dłoni.
  bool _mirror = false;
  Timer? _countdown;
  int _secondsLeft = 0;

  late bool _retakeBase = widget.retakeBase;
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
    _countdown?.cancel();
    unawaited(_camera?.dispose());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        // W tle system i tak zabiera aparat.
        _cancelCountdown();
        unawaited(_stopCamera());
      case AppLifecycleState.resumed:
        // Także po powrocie z Ustawień, gdzie można było dać dostęp.
        if (_camera == null) unawaited(_startCamera());
      case _:
        break;
    }
  }

  Future<void> _stopCamera() async {
    final camera = _camera;
    if (camera == null) return;
    setState(() => _camera = null);
    await camera.dispose();
  }

  Future<void> _startCamera() async {
    if (_starting) return;
    _starting = true;
    CameraController? camera;
    String? problem;
    try {
      _cameras = await ref.read(availableCamerasProvider)();
      if (_cameras.isEmpty) {
        problem = 'Aparat jest niedostępny. Wybierz zdjęcie z galerii.';
      } else {
        camera = CameraController(
          _cameras.firstWhere(
            (c) => c.lensDirection == _direction,
            orElse: () => _cameras.first,
          ),
          ResolutionPreset.veryHigh,
          enableAudio: false,
        );
        await camera.initialize();
        // Lampa zmieniałaby światło między zdjęciami.
        await camera.setFlashMode(FlashMode.off);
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

  Future<void> _flipCamera() async {
    _direction = _direction == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    await _stopCamera();
    if (mounted) await _startCamera();
  }

  Future<void> _toggleMirror() async {
    final toBack = !_mirror && _direction != CameraLensDirection.back;
    setState(() {
      _mirror = !_mirror;
      // Telefon jest w dłoni, więc nie trzeba do nikogo wracać.
      _delay = _mirror ? _delays.last : _delays.first;
    });
    if (toBack) await _flipCamera();
  }

  void _cancelCountdown() {
    _countdown?.cancel();
    if (_countdown != null && mounted) setState(() => _countdown = null);
  }

  void _onShutter() {
    if (_countdown != null) return _cancelCountdown();
    if (_delay == 0) {
      unawaited(_use(_takePhoto));
      return;
    }
    setState(() {
      _secondsLeft = _delay;
      _countdown = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_secondsLeft > 1) {
          unawaited(SystemSound.play(SystemSoundType.click));
          setState(() => _secondsLeft--);
        } else {
          _cancelCountdown();
          unawaited(_use(_takePhoto));
        }
      });
    });
  }

  Future<String?> _takePhoto() async {
    final photo = await _camera!.takePicture();
    unawaited(HapticFeedback.lightImpact());
    return photo.path;
  }

  Future<void> _use(Future<String?> Function() getPhoto) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      var photo = await getPhoto();
      if (photo == null || !mounted) return;
      if (_mirror) {
        final original = photo;
        photo = await Navigator.of(context).push<String>(
          MaterialPageRoute(
            builder: (context) => MirrorScreen(photoPath: original),
          ),
        );
        if (photo == null || !mounted) return;
      }
      final prepared = photo;
      final template = ref.read(templateProvider).value;
      final isBase = template == null || _retakeBase;
      final saved = await Navigator.of(context).push<int>(
        MaterialPageRoute(
          builder: (context) => LinesScreen(
            photoPath: prepared,
            isBase: isBase,
            initialLines: template == null ? BodyLines.initial : template.lines,
          ),
        ),
      );
      if (saved == null || !mounted) return;
      setState(() {
        _retakeBase = false;
        _added += saved;
      });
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
    final template = ref.watch(templateProvider).value;
    final isBase = template == null || _retakeBase;
    final camera = _camera;
    final counting = _countdown != null;
    final idle = !_busy && !counting;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 20, 4),
              child: Row(
                children: [
                  const CloseButton(),
                  TagChip(
                    label: 'Lustro',
                    selected: _mirror,
                    onTap: idle ? _toggleMirror : () {},
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        isBase
                            ? 'ZDJĘCIE BAZOWE'
                            : _added > 0
                            ? 'DODANO: $_added'
                            : _mirror
                            ? 'PRZODEM, TELEFON PRZY TWARZY'
                            : 'STAŃ JAK NA NAKŁADCE',
                        textAlign: TextAlign.right,
                        style: AppTypography.label.copyWith(color: colors.ink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: camera != null
                      ? CameraPreview(
                          camera,
                          child: _Overlay(
                            photo: isBase
                                ? null
                                : ref
                                      .watch(imageStoreProvider)
                                      .file(template.photoPath),
                            // Podgląd z przodu jest lustrzany, a zapisane
                            // zdjęcie nie, więc nakładkę też odbijamy.
                            // W lustrze jest tak samo.
                            mirrored:
                                _mirror ||
                                camera.description.lensDirection ==
                                    CameraLensDirection.front,
                            mirrorPose: _mirror,
                            secondsLeft: counting ? _secondsLeft : null,
                          ),
                        )
                      : AspectRatio(
                          aspectRatio: poseAspectRatio,
                          child: ColoredBox(
                            color: colors.surface,
                            child: Center(
                              child: _cameraProblem == null
                                  ? const CircularProgressIndicator()
                                  : Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Text(
                                        _cameraProblem!,
                                        textAlign: TextAlign.center,
                                        style: AppTypography.body.copyWith(
                                          color: colors.ink,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                        ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Center(
                      child: IconButton(
                        tooltip: 'Wybierz z galerii',
                        iconSize: 28,
                        onPressed: idle
                            ? () => _use(ref.read(photoSourceProvider).pickPose)
                            : null,
                        icon: const Icon(Icons.photo_library_outlined),
                      ),
                    ),
                  ),
                  _ShutterButton(
                    counting: counting,
                    onPressed: camera == null || _busy ? null : _onShutter,
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          style: TextButton.styleFrom(
                            minimumSize: const Size.square(48),
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: idle
                              ? () => setState(
                                  () => _delay =
                                      _delays[(_delays.indexOf(_delay) + 1) %
                                          _delays.length],
                                )
                              : null,
                          child: Text(
                            '$_delay S',
                            semanticsLabel: 'Samowyzwalacz: $_delay sekund',
                            textScaler: TextScaler.noScaling,
                            style: AppTypography.label.copyWith(
                              fontSize: 14,
                              color: colors.ink,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Przełącz aparat',
                          onPressed: idle && !_mirror && _cameras.length > 1
                              ? _flipCamera
                              : null,
                          icon: const Icon(Icons.cameraswitch_outlined),
                        ),
                      ],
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

class _Overlay extends StatelessWidget {
  const _Overlay({
    required this.photo,
    required this.mirrored,
    required this.mirrorPose,
    required this.secondsLeft,
  });

  final File? photo;
  final bool mirrored;
  final bool mirrorPose;
  final int? secondsLeft;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (photo == null)
          PoseGuide(mirror: mirrorPose)
        else
          Opacity(
            opacity: 0.4,
            child: Transform.flip(
              flipX: mirrored,
              child: Image.file(photo!, fit: BoxFit.cover),
            ),
          ),
        if (secondsLeft != null)
          Center(
            // Duża cyfra ma być czytelna z kilku kroków.
            child: Text(
              '$secondsLeft',
              textScaler: TextScaler.noScaling,
              style: AppTypography.title.copyWith(
                fontSize: 180,
                color: Colors.white,
                shadows: const [Shadow(blurRadius: 24)],
              ),
            ),
          ),
      ],
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.counting, required this.onPressed});

  final bool counting;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return IconButton.filled(
      tooltip: counting ? 'Zatrzymaj odliczanie' : 'Zrób zdjęcie',
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: colors.accent,
        foregroundColor: colors.onAccent,
        disabledBackgroundColor: colors.line,
        disabledForegroundColor: colors.muted,
        fixedSize: const Size.square(72),
      ),
      icon: Icon(
        counting ? Icons.close : Icons.photo_camera_outlined,
        size: 28,
      ),
    );
  }
}
