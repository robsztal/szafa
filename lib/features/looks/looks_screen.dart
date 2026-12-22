import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/outfits_repository.dart';
import '../../domain/body.dart';
import '../../shared/widgets/empty_screen.dart';
import '../../shared/widgets/screen_title.dart';
import '../../shared/widgets/section_label.dart';
import '../builder/body_stack.dart';
import 'look_screen.dart';

class LooksScreen extends ConsumerWidget {
  const LooksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final looksState = ref.watch(looksProvider);
    final templateState = ref.watch(templateProvider);
    if (looksState.hasError || templateState.hasError) {
      return const EmptyScreen(
        title: 'Looki',
        label: 'Błąd',
        message: 'Nie udało się wczytać looków. Uruchom aplikację ponownie.',
      );
    }
    if (!looksState.hasValue || !templateState.hasValue) {
      return const Scaffold();
    }

    final looks = looksState.requireValue;
    final template = templateState.value;
    if (looks.isEmpty || template == null) {
      return const EmptyScreen(
        title: 'Looki',
        label: '0 looków',
        message:
            'Nie masz jeszcze zapisanych looków. Złóż zestaw w Kreatorze '
            'i stuknij „Zapisz look”.',
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ScreenTitle('Looki'),
                    const SizedBox(height: 8),
                    SectionLabel(looksCount(looks.length)),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              sliver: SliverGrid.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 200,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: poseAspectRatio,
                ),
                itemCount: looks.length,
                itemBuilder: (context, index) =>
                    LookTile(look: looks[index], template: template),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String looksCount(int count) {
  if (count == 1) return '1 look';
  final few =
      count % 10 >= 2 &&
      count % 10 <= 4 &&
      (count % 100 < 12 || count % 100 > 14);
  return few ? '$count looki' : '$count looków';
}

class LookTile extends StatelessWidget {
  const LookTile({super.key, required this.look, required this.template});

  final Look look;
  final PoseTemplate template;

  @override
  Widget build(BuildContext context) {
    final name = look.outfit.name;
    return Semantics(
      button: true,
      label: name ?? 'Look bez nazwy',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: Material(
        color: AppColors.of(context).surface,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            BodyPreview(template: template, items: look.items, cacheWidth: 540),
            if (name != null)
              Align(
                alignment: Alignment.bottomLeft,
                child: Container(
                  margin: const EdgeInsets.all(10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body.copyWith(color: Colors.white),
                  ),
                ),
              ),
            // Na wierzchu, żeby było widać efekt stuknięcia.
            Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: () => _open(context)),
            ),
          ],
        ),
      ),
    );
  }

  void _open(BuildContext context) {
    // Komunikat po zapisie zakryłby przycisk na dole podglądu.
    ScaffoldMessenger.of(context).clearSnackBars();
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (context) => LookScreen(look: look, template: template),
      ),
    );
  }
}
