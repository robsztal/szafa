import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/pose.dart';
import '../../domain/tags.dart';

/// Sekcja, do której dopasowuje się zdjęcie rzeczy. Null dla sukienki, bo
/// zajmuje całe ciało.
Slot? sectionOf(Item item) => item.slots.length > 1 ? null : item.slots.first;

/// Położenie zdjęcia względem bazowego: automatyczne z poprawką ręczną.
///
/// [lane] to sekcja rzeczy; null, gdy rzecz zajmuje całe ciało.
Placement placementOf(PosePhoto? photo, PosePhoto? base, {Slot? lane}) =>
    photo == null
    ? Placement.identity
    : automaticPlacement(photo, base, lane: lane).then(photo.adjustment);

Placement automaticPlacement(PosePhoto photo, PosePhoto? base, {Slot? lane}) {
  if (base == null || base.path == photo.path) return Placement.identity;
  final mirror = isMirrorPhoto(photo.path) || isMirrorPhoto(base.path);
  return mirror && lane != null
      ? alignSection(photo.pose, base.pose, lane)
      : alignPose(photo.pose, base.pose);
}

/// Przesuwa i skaluje warstwę o rozmiarze kadru.
class PlacedPose extends StatelessWidget {
  const PlacedPose({super.key, required this.placement, required this.child});

  final Placement placement;
  final Widget child;

  @override
  Widget build(BuildContext context) => placement.isIdentity
      ? child
      : LayoutBuilder(
          builder: (context, constraints) => Transform(
            transform: Matrix4.identity()
              ..translateByDouble(
                placement.dx * constraints.maxWidth,
                placement.dy * constraints.maxHeight,
                0,
                1,
              )
              ..scaleByDouble(placement.scale, placement.scale, 1, 1),
            child: child,
          ),
        );
}

enum PosePart { person, body, arms }

/// Zdjęcie sylwetki przycięte do paska [top]–[bottom] i części ciała.
class PoseLayer extends ConsumerWidget {
  const PoseLayer({
    super.key,
    required this.photoPath,
    this.maskPath,
    this.part = PosePart.person,
    required this.top,
    required this.bottom,
    this.cacheWidth,
  });

  /// Szerokość wygaszania krawędzi. Pasek z tłem potrzebuje szerszego, żeby
  /// ukryć różnice światła; przy wyciętym prześwitywałoby ubranie pod spodem.
  double get _feather => maskPath == null ? 0.012 : 0.003;

  final String photoPath;

  /// Null: pasek razem z tłem zdjęcia.
  final String? maskPath;
  final PosePart part;
  final double top;
  final double bottom;
  final int? cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = Image.file(
      ref.watch(imageStoreProvider).file(photoPath),
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      excludeFromSemantics: true,
    );
    final maskPath = this.maskPath;
    if (maskPath == null) return _strip(image);

    final state = ref.watch(poseMasksProvider(maskPath));
    // Bez maski mignęłoby tło całego zdjęcia.
    if (state.isLoading && !state.hasValue) return const SizedBox.expand();
    final masks = state.value;
    if (masks == null) {
      return part == PosePart.arms ? const SizedBox.expand() : _strip(image);
    }
    return _strip(
      ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (rect) => _maskShader(switch (part) {
          PosePart.person => masks.person,
          PosePart.body => masks.body,
          PosePart.arms => masks.arms,
        }, rect),
        child: image,
      ),
    );
  }

  static Shader _maskShader(ui.Image mask, Rect rect) => ImageShader(
    mask,
    TileMode.clamp,
    TileMode.clamp,
    (Matrix4.identity()..scaleByDouble(
          rect.width / mask.width,
          rect.height / mask.height,
          1,
          1,
        ))
        .storage,
    filterQuality: FilterQuality.medium,
  );

  /// Miękkie krawędzie paska.
  Widget _strip(Widget child) {
    final fromEdge = top <= 0;
    final toEdge = bottom >= 1;
    if (fromEdge && toEdge) return child;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          fromEdge ? Colors.black : Colors.transparent,
          Colors.black,
          Colors.black,
          toEdge ? Colors.black : Colors.transparent,
        ],
        // Pasek zaczyna się trochę wyżej, żeby pod wygaszonym dołem sekcji
        // nad nim było już właściwe ubranie, a nie tło.
        stops: [
          fromEdge ? 0 : top - 2 * _feather,
          fromEdge ? 0 : top - _feather,
          toEdge ? 1 : bottom - _feather,
          toEdge ? 1 : bottom,
        ],
      ).createShader(rect),
      child: child,
    );
  }
}
