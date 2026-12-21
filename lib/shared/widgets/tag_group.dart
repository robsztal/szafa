import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../domain/tags.dart';
import 'section_label.dart';
import 'tag_chip.dart';

Set<T> _toggled<T>(Set<T> selected, T value) => selected.contains(value)
    ? ({...selected}..remove(value))
    : {...selected, value};

/// Etykieta i zestaw tagów wielokrotnego wyboru.
class TagGroup<T> extends StatelessWidget {
  const TagGroup({
    super.key,
    required this.title,
    required this.values,
    required this.selected,
    required this.label,
    required this.onChanged,
  });

  final String title;
  final List<T> values;
  final Set<T> selected;
  final String Function(T) label;
  final ValueChanged<Set<T>> onChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SectionLabel(title),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final value in values)
            TagChip(
              label: label(value),
              selected: selected.contains(value),
              onTap: () => onChanged(_toggled(selected, value)),
            ),
        ],
      ),
    ],
  );
}

/// Paleta kółek; nazwy wybranych kolorów widać w etykiecie.
class ColorGroup extends StatelessWidget {
  const ColorGroup({
    super.key,
    this.title = 'Kolor',
    required this.selected,
    required this.onChanged,
  });

  final String title;
  final Set<ItemColor> selected;
  final ValueChanged<Set<ItemColor>> onChanged;

  @override
  Widget build(BuildContext context) {
    final names = [
      for (final color in ItemColor.values)
        if (selected.contains(color)) color.label,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(names.isEmpty ? title : '$title: ${names.join(', ')}'),
        const SizedBox(height: 4),
        Wrap(
          children: [
            for (final color in ItemColor.values)
              _Swatch(
                color: color,
                selected: selected.contains(color),
                onTap: () => onChanged(_toggled(selected, color)),
              ),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final ItemColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final onSwatch = color.swatch.computeLuminance() > 0.35
        ? Colors.black
        : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      label: color.label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: color.label,
        child: InkResponse(
          onTap: onTap,
          radius: 22,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: color.swatch,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.ink : colors.muted,
                    width: selected ? 3 : 1,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check, size: 18, color: onSwatch)
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
