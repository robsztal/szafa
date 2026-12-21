import 'tags.dart';

/// Opis rzeczy nadawany przez użytkownika.
class ItemTags {
  const ItemTags({
    this.styles = const {},
    this.seasons = const {},
    this.colors = const {},
    this.name,
  });

  final Set<Style> styles;
  final Set<Season> seasons;
  final Set<ItemColor> colors;
  final String? name;
}
