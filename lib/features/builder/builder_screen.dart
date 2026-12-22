import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../shared/filters/filter_sheet.dart';
import '../../shared/widgets/empty_screen.dart';
import '../../shared/widgets/screen_title.dart';
import '../backup/backup_screen.dart';
import 'body_stack.dart';
import 'builder_state.dart';
import 'lane_sheet.dart';
import 'save_look_sheet.dart';

class BuilderScreen extends ConsumerWidget {
  const BuilderScreen({super.key});

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final saved = await showSaveLookSheet(context);
    if (!(saved ?? false) || !context.mounted) return;
    ref.read(builderProvider.notifier).closeLook();
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(const SnackBar(content: Text('Look zapisany')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templateState = ref.watch(templateProvider);
    final itemsState = ref.watch(itemsProvider);
    if (templateState.hasError || itemsState.hasError) {
      return const EmptyScreen(
        title: 'Kreator',
        label: 'Błąd',
        message: 'Nie udało się wczytać szafy. Uruchom aplikację ponownie.',
      );
    }
    if (!templateState.hasValue || !itemsState.hasValue) {
      return const Scaffold();
    }

    final template = templateState.value;
    if (template == null) {
      return const EmptyScreen(
        title: 'Kreator',
        label: 'Zacznij od siebie',
        message:
            'Stuknij + i zrób sobie zdjęcie bazowe: całą sylwetkę, przodem, '
            'z rękami lekko odsuniętymi od ciała. Na nim będziesz '
            'przewijać ubrania.',
        action: RestoreBackupButton(),
      );
    }

    final state = ref.watch(builderProvider);
    final lanes = ref.watch(lanesProvider);
    final controller = ref.read(builderProvider.notifier);
    const buttonSize = Size.fromHeight(48);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
              child: Row(
                children: [
                  const Expanded(child: ScreenTitle('Kreator')),
                  IconButton(
                    tooltip: 'Nowe zdjęcie bazowe',
                    onPressed: () =>
                        context.push(Routes.capture, extra: Routes.retakeBase),
                    icon: const Icon(Icons.accessibility_new),
                  ),
                  FilterButton(
                    filter: state.filter,
                    onChanged: controller.setFilter,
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
                    child: BodyStack(
                      template: template,
                      lanes: lanes,
                      selected: state.selected,
                      locked: state.locked,
                      onSelected: controller.select,
                      onLockToggled: controller.toggleLock,
                      onLaneTapped: (lane) => showLaneSheet(
                        context,
                        lane: lane,
                        template: template,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: lanes.values.every((items) => items.isEmpty)
                          ? null
                          : () {
                              HapticFeedback.mediumImpact();
                              controller.shuffle(lanes);
                            },
                      style: OutlinedButton.styleFrom(minimumSize: buttonSize),
                      icon: const Icon(Icons.casino_outlined),
                      label: const Text('Losuj'),
                    ),
                  ),
                  Expanded(
                    child: FilledButton(
                      onPressed: ref.watch(wornProvider).isEmpty
                          ? null
                          : () => _save(context, ref),
                      style: FilledButton.styleFrom(minimumSize: buttonSize),
                      child: const Text('Zapisz look'),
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
