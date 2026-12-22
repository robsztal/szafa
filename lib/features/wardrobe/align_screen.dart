import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../domain/pose.dart';
import '../../shared/widgets/pose_layer.dart';

/// Ręczne nałożenie zdjęcia na zdjęcie bazowe: przesuwanie i szczypanie.
class AlignScreen extends ConsumerStatefulWidget {
  const AlignScreen({super.key, required this.item, required this.base});

  final Item item;
  final PoseTemplate base;

  @override
  ConsumerState<AlignScreen> createState() => _AlignScreenState();
}

class _AlignScreenState extends ConsumerState<AlignScreen> {
  late final PosePhoto? _photo = ref
      .read(posePhotosProvider)
      .value?[widget.item.photoPath];
  late final Placement _saved = _photo?.adjustment ?? Placement.identity;
  late Placement _adjustment = _saved;
  late Placement _gestureStart;
  late Offset _focalStart;
  bool _saving = false;

  void _onScaleStart(ScaleStartDetails details) {
    _gestureStart = _adjustment;
    _focalStart = details.localFocalPoint;
  }

  void _onScaleUpdate(ScaleUpdateDetails details, Size size) {
    final scale = (_gestureStart.scale * details.scale).clamp(0.5, 2.0);
    final ratio = scale / _gestureStart.scale;
    final focal = details.localFocalPoint;
    // Punkt pod palcami zostaje pod palcami.
    setState(
      () => _adjustment = Placement(
        scale: scale,
        dx:
            (focal.dx - ratio * _focalStart.dx) / size.width +
            ratio * _gestureStart.dx,
        dy:
            (focal.dy - ratio * _focalStart.dy) / size.height +
            ratio * _gestureStart.dy,
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(itemsRepositoryProvider)
          .setAdjustment(widget.item.photoPath, _adjustment);
      if (mounted) Navigator.of(context).pop();
    } on Exception {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nie udało się zapisać. Spróbuj ponownie.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = ref.watch(imageStoreProvider);
    final base = ref.watch(posePhotosProvider).value?[widget.base.photoPath];
    final automatic = _photo == null
        ? Placement.identity
        : automaticPlacement(_photo, base, lane: sectionOf(widget.item));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  const CloseButton(),
                  Expanded(
                    child: Text(
                      'Przesuń palcem, powiększ dwoma.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: AppColors.of(context).ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Dopasowanie automatyczne',
                    onPressed: _adjustment.isIdentity
                        ? null
                        : () =>
                              setState(() => _adjustment = Placement.identity),
                    icon: const Icon(Icons.restart_alt),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: poseAspectRatio,
                  child: LayoutBuilder(
                    builder: (context, constraints) => GestureDetector(
                      onScaleStart: _onScaleStart,
                      onScaleUpdate: (details) =>
                          _onScaleUpdate(details, constraints.biggest),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.file(
                              images.file(widget.base.photoPath),
                              fit: BoxFit.cover,
                              semanticLabel: 'Zdjęcie bazowe',
                            ),
                            Opacity(
                              opacity: 0.55,
                              child: PlacedPose(
                                placement: automatic.then(_adjustment),
                                child: Image.file(
                                  images.file(widget.item.photoPath),
                                  fit: BoxFit.cover,
                                  semanticLabel: 'Dopasowywane zdjęcie',
                                ),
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
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving || _same(_adjustment, _saved)
                      ? null
                      : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Zapisz dopasowanie'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _same(Placement a, Placement b) =>
      max(
        (a.scale - b.scale).abs(),
        max((a.dx - b.dx).abs(), (a.dy - b.dy).abs()),
      ) <
      1e-6;
}
