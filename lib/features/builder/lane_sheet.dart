import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/body.dart';
import '../../domain/tags.dart';
import '../../shared/widgets/pose_strip.dart';
import '../../shared/widgets/section_label.dart';
import 'builder_state.dart';

/// Kafelki jednej sekcji; stuknięcie zakłada rzecz i zamyka arkusz.
Future<void> showLaneSheet(
  BuildContext context, {
  required Slot lane,
  required PoseTemplate template,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: AppColors.of(context).background,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.6,
    maxChildSize: 0.95,
    builder: (context, scroll) =>
        _LaneTiles(lane: lane, template: template, scroll: scroll),
  ),
);

class _LaneTiles extends ConsumerWidget {
  const _LaneTiles({
    required this.lane,
    required this.template,
    required this.scroll,
  });

  final Slot lane;
  final PoseTemplate template;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = ref.watch(imageStoreProvider);
    final items = ref.watch(lanesProvider)[lane]!;
    final state = ref.watch(builderProvider);
    final (top, bottom) = laneZone(lane, template.lines);
    final selectedIndex = items.indexWhere(
      (item) => item.id == state.selected[lane],
    );

    void choose(String? id) {
      ref.read(builderProvider.notifier).select(lane, id);
      Navigator.of(context).pop();
    }

    return CustomScrollView(
      controller: scroll,
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionLabel('${lane.label}: ${items.length}'),
                if (items.isEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    state.filter.isEmpty
                        ? 'Nie masz jeszcze rzeczy w tej sekcji. '
                              'Dodaj je przyciskiem +.'
                        : 'Nic nie pasuje do wybranych filtrów.',
                    style: AppTypography.body.copyWith(
                      color: AppColors.of(context).ink,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 140,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 3 / 4,
            ),
            itemCount: items.length + 1,
            itemBuilder: (context, index) => index == 0
                ? _Tile(
                    selected: selectedIndex < 0,
                    onTap: () => choose(null),
                    child: PoseStrip(
                      file: images.file(template.photoPath),
                      top: top,
                      bottom: bottom,
                      label: 'Zdjęcie bazowe',
                    ),
                  )
                : _Tile(
                    selected: selectedIndex == index - 1,
                    onTap: () => choose(items[index - 1].id),
                    child: ItemPhoto(
                      item: items[index - 1],
                      file: images.file(items[index - 1].photoPath),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              foregroundDecoration: selected
                  ? BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colors.accent, width: 3),
                    )
                  : null,
              child: SizedBox.expand(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
