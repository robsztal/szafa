import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../domain/tags.dart';
import '../../shared/widgets/empty_screen.dart';
import '../../shared/widgets/pose_strip.dart';
import '../../shared/widgets/screen_title.dart';
import '../../shared/widgets/section_label.dart';
import '../../shared/widgets/tag_chip.dart';
import 'filter_sheet.dart';
import 'item_filter.dart';
import 'item_screen.dart';

class WardrobeScreen extends ConsumerStatefulWidget {
  const WardrobeScreen({super.key});

  @override
  ConsumerState<WardrobeScreen> createState() => _WardrobeScreenState();
}

class _WardrobeScreenState extends ConsumerState<WardrobeScreen> {
  ItemFilter _filter = const ItemFilter();
  bool _showArchive = false;

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(itemsProvider);
    final archive = ref.watch(archivedItemsProvider);
    if (current.hasError || archive.hasError) {
      return const EmptyScreen(
        title: 'Szafa',
        label: 'Błąd',
        message: 'Nie udało się wczytać szafy. Uruchom aplikację ponownie.',
      );
    }
    if (!current.hasValue || !archive.hasValue) return const Scaffold();

    final archived = archive.requireValue;
    if (current.requireValue.isEmpty && archived.isEmpty) {
      return const EmptyScreen(
        title: 'Szafa',
        label: '0 rzeczy',
        message: 'Szafa jest pusta. Dodaj pierwszą rzecz przyciskiem +.',
      );
    }

    // Po przywróceniu ostatniej rzeczy archiwum samo się zamyka.
    final inArchive = _showArchive && archived.isNotEmpty;
    final all = inArchive ? archived : current.requireValue;
    final items = all.where(_filter.matches).toList();
    final slots = [
      for (final slot in Slot.values)
        if (slot == _filter.slot || all.any((i) => i.slots.contains(slot)))
          slot,
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 8, 0),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: ScreenTitle(inArchive ? 'Archiwum' : 'Szafa'),
                    ),
                    if (archived.isNotEmpty)
                      IconButton(
                        tooltip: inArchive ? 'Wróć do szafy' : 'Archiwum',
                        isSelected: inArchive,
                        onPressed: () =>
                            setState(() => _showArchive = !inArchive),
                        icon: const Icon(Icons.inventory_2_outlined),
                        selectedIcon: const Icon(Icons.inventory_2),
                      ),
                    IconButton(
                      tooltip: 'Filtry',
                      onPressed: () => showFilterSheet(
                        context,
                        filter: _filter,
                        onChanged: (filter) => setState(() => _filter = filter),
                      ),
                      icon: Badge(
                        isLabelVisible: _filter.tagCount > 0,
                        label: Text('${_filter.tagCount}'),
                        backgroundColor: AppColors.of(context).accent,
                        textColor: AppColors.of(context).onAccent,
                        child: const Icon(Icons.tune),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              sliver: SliverToBoxAdapter(
                child: SectionLabel(
                  _filter.isEmpty
                      ? _count(all.length)
                      : '${items.length} z ${_count(all.length)}',
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  spacing: 8,
                  children: [
                    TagChip(
                      label: 'Wszystko',
                      selected: _filter.slot == null,
                      onTap: () =>
                          setState(() => _filter = _filter.withSlot(null)),
                    ),
                    for (final slot in slots)
                      TagChip(
                        label: slot.label,
                        selected: _filter.slot == slot,
                        onTap: () =>
                            setState(() => _filter = _filter.withSlot(slot)),
                      ),
                  ],
                ),
              ),
            ),
            if (items.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _filter.isEmpty
                            ? 'Wszystkie rzeczy są w archiwum.'
                            : 'Nic nie pasuje do tych filtrów.',
                        style: AppTypography.body.copyWith(
                          color: AppColors.of(context).ink,
                        ),
                      ),
                      if (!_filter.isEmpty)
                        TextButton(
                          onPressed: () =>
                              setState(() => _filter = const ItemFilter()),
                          child: const Text('Pokaż wszystko'),
                        ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 3 / 4,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, index) => _ItemTile(items[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String _count(int count) => count == 1 ? '1 rzecz' : '$count rzeczy';

class _ItemTile extends ConsumerWidget {
  const _ItemTile(this.item);

  final Item item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => MergeSemantics(
    child: Material(
      color: AppColors.of(context).surface,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context, rootNavigator: true).push(
          MaterialPageRoute<void>(builder: (context) => ItemScreen(item: item)),
        ),
        child: SizedBox.expand(
          child: Semantics(
            button: true,
            child: ItemPhoto(
              item: item,
              file: ref.watch(imageStoreProvider).file(item.photoPath),
            ),
          ),
        ),
      ),
    ),
  );
}
