import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../data/db/database.dart';
import '../../domain/body.dart';

/// Miniatura rzeczy; ze zdjęcia sylwetki pokazuje tylko jej pasek.
class ItemPhoto extends StatelessWidget {
  const ItemPhoto({super.key, required this.item, required this.file});

  final Item item;
  final File file;

  @override
  Widget build(BuildContext context) => PoseStrip(
    file: file,
    top: item.cropTop ?? 0,
    bottom: item.cropBottom ?? 1,
    label: itemLabel(item),
  );
}

String itemLabel(Item item) =>
    item.name ?? item.slots.map((slot) => slot.label).join(', ');

class PoseStrip extends StatelessWidget {
  const PoseStrip({
    super.key,
    required this.file,
    required this.top,
    required this.bottom,
    this.label,
  });

  final File file;
  final double top;
  final double bottom;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final image = Image.file(
      file,
      fit: BoxFit.cover,
      cacheWidth: 720,
      semanticLabel: label,
      excludeFromSemantics: label == null,
      errorBuilder: (context, error, stack) => Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.of(context).muted,
      ),
    );
    if (top == 0 && bottom == 1) return image;

    const width = 360.0;
    const height = width / poseAspectRatio;
    // Niski pasek (buty) pokazujemy cały na wysokość, ale bez pustych boków
    // kadru, bo inaczej buty byłyby bardzo małe.
    final low = bottom - top < 0.25;
    final visibleWidth = low ? width * 0.6 : width;
    return FittedBox(
      fit: low ? BoxFit.contain : BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: visibleWidth,
        height: height * (bottom - top),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: (visibleWidth - width) / 2,
              top: -height * top,
              width: width,
              height: height,
              child: image,
            ),
          ],
        ),
      ),
    );
  }
}
