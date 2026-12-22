import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../domain/tags.dart';
import '../widgets/tag_group.dart';
import 'item_filter.dart';

/// Przycisk filtrów z liczbą wybranych tagów.
class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final ItemFilter filter;
  final ValueChanged<ItemFilter> onChanged;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Filtry',
    onPressed: () =>
        _showFilterSheet(context, filter: filter, onChanged: onChanged),
    icon: Badge(
      isLabelVisible: filter.tagCount > 0,
      label: Text('${filter.tagCount}'),
      backgroundColor: AppColors.of(context).accent,
      textColor: AppColors.of(context).onAccent,
      child: const Icon(Icons.tune),
    ),
  );
}

/// Filtry tagów; ekran pod spodem zmienia się od razu.
Future<void> _showFilterSheet(
  BuildContext context, {
  required ItemFilter filter,
  required ValueChanged<ItemFilter> onChanged,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  useSafeArea: true,
  showDragHandle: true,
  backgroundColor: AppColors.of(context).background,
  builder: (context) => _FilterSheet(initial: filter, onChanged: onChanged),
);

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({required this.initial, required this.onChanged});

  final ItemFilter initial;
  final ValueChanged<ItemFilter> onChanged;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late ItemFilter _filter = widget.initial;

  void _update({
    Set<Style>? styles,
    Set<Season>? seasons,
    Set<ItemColor>? colors,
  }) {
    setState(
      () => _filter = ItemFilter(
        slot: _filter.slot,
        styles: styles ?? _filter.styles,
        seasons: seasons ?? _filter.seasons,
        colors: colors ?? _filter.colors,
      ),
    );
    widget.onChanged(_filter);
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
    child: SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          TagGroup(
            title: 'Styl',
            values: Style.values,
            selected: _filter.styles,
            label: (style) => style.label,
            onChanged: (value) => _update(styles: value),
          ),
          const SizedBox(height: 24),
          TagGroup(
            title: 'Pora roku',
            values: Season.values,
            selected: _filter.seasons,
            label: (season) => season.label,
            onChanged: (value) => _update(seasons: value),
          ),
          const SizedBox(height: 24),
          ColorGroup(
            selected: _filter.colors,
            onChanged: (value) => _update(colors: value),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: _filter.tagCount == 0
                ? null
                : () => _update(
                    styles: const {},
                    seasons: const {},
                    colors: const {},
                  ),
            child: const Text('Wyczyść filtry'),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: const Text('Gotowe'),
          ),
        ],
      ),
    ),
  );
}
