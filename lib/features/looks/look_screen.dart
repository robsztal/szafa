import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/outfits_repository.dart';
import '../../domain/body.dart';
import '../builder/body_stack.dart';
import '../builder/builder_state.dart';

/// Podgląd zapisanego looku.
class LookScreen extends ConsumerWidget {
  const LookScreen({super.key, required this.look, required this.template});

  final Look look;
  final PoseTemplate template;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Usunąć ten look?'),
        content: const Text('Ubrania zostaną w szafie.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Anuluj'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Usuń'),
          ),
        ],
      ),
    );
    if (!(confirmed ?? false) || !context.mounted) return;
    try {
      await ref.read(outfitsRepositoryProvider).delete(look.outfit.id);
    } on Exception {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nie udało się usunąć. Spróbuj ponownie.'),
        ),
      );
      return;
    }
    if (!context.mounted) return;
    // Usuniętego looku nie da się już nadpisać z Kreatora.
    if (ref.read(builderProvider).look?.outfit.id == look.outfit.id) {
      ref.read(builderProvider.notifier).closeLook();
    }
    Navigator.of(context).pop();
  }

  void _edit(BuildContext context, WidgetRef ref) {
    final router = GoRouter.of(context);
    ref.read(builderProvider.notifier).open(look);
    Navigator.of(context).pop();
    router.go(Routes.builder);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = look.outfit.name;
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
                      name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: AppColors.of(context).ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Usuń look',
                    onPressed: () => _delete(context, ref),
                    icon: const Icon(Icons.delete_outline),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: poseAspectRatio,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Semantics(
                      image: true,
                      label: 'Podgląd looku',
                      child: BodyPreview(template: template, items: look.items),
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
                  onPressed: () => _edit(context, ref),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: const Text('Otwórz w kreatorze'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
