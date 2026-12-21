import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../shared/widgets/empty_screen.dart';
import '../../shared/widgets/screen_title.dart';
import 'body_stack.dart';

class BuilderScreen extends ConsumerWidget {
  const BuilderScreen({super.key});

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
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
              child: Row(
                children: [
                  const Expanded(child: ScreenTitle('Kreator')),
                  IconButton(
                    tooltip: 'Nowe zdjęcie bazowe',
                    onPressed: () =>
                        context.push(Routes.capture, extra: Routes.retakeBase),
                    icon: const Icon(Icons.accessibility_new),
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
                      items: [
                        for (final item in itemsState.requireValue)
                          if (item.cropTop != null) item,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
