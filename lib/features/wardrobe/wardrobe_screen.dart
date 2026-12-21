import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../shared/widgets/empty_screen.dart';
import '../../shared/widgets/screen_title.dart';
import '../../shared/widgets/section_label.dart';

class WardrobeScreen extends ConsumerWidget {
  const WardrobeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(itemsProvider)) {
      AsyncValue(value: final items?) when items.isNotEmpty => _ItemGrid(items),
      AsyncValue(hasValue: true) => const EmptyScreen(
        title: 'Szafa',
        label: '0 rzeczy',
        message: 'Szafa jest pusta. Dodaj pierwszą rzecz przyciskiem +.',
      ),
      AsyncValue(hasError: true) => const EmptyScreen(
        title: 'Szafa',
        label: 'Błąd',
        message: 'Nie udało się wczytać szafy. Uruchom aplikację ponownie.',
      ),
      _ => const Scaffold(),
    };
  }
}

class _ItemGrid extends ConsumerWidget {
  const _ItemGrid(this.items);

  final List<Item> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColors.of(context);
    final images = ref.watch(imageStoreProvider);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              sliver: SliverList.list(
                children: [
                  const ScreenTitle('Szafa'),
                  const SizedBox(height: 8),
                  SectionLabel(
                    items.length == 1 ? '1 rzecz' : '${items.length} rzeczy',
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 3 / 4,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: ColoredBox(
                      color: colors.surface,
                      child: _ItemPhoto(
                        item: item,
                        file: images.file(item.photoPath),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Zdjęcie rzeczy; ze zdjęcia sylwetki pokazuje tylko jej pasek.
class _ItemPhoto extends StatelessWidget {
  const _ItemPhoto({required this.item, required this.file});

  final Item item;
  final File file;

  @override
  Widget build(BuildContext context) {
    final image = Image.file(
      file,
      fit: BoxFit.cover,
      cacheWidth: 720,
      semanticLabel:
          item.name ?? item.slots.map((slot) => slot.label).join(', '),
      errorBuilder: (context, error, stack) => Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.of(context).muted,
      ),
    );
    final top = item.cropTop;
    final bottom = item.cropBottom;
    if (top == null || bottom == null) return image;

    const width = 360.0;
    const height = width / poseAspectRatio;
    return FittedBox(
      // Niski pasek (buty) pokazujemy cały, bo wypełnienie ucina boki.
      fit: bottom - top < 0.25 ? BoxFit.contain : BoxFit.cover,
      clipBehavior: Clip.hardEdge,
      child: SizedBox(
        width: width,
        height: height * (bottom - top),
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            Positioned(
              left: 0,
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
