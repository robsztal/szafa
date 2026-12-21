import '../../data/db/database.dart';
import '../../domain/tags.dart';

/// Filtr szafy. W obrębie grupy wystarczy jeden wspólny tag, a grupy
/// łączą się: „lato lub wiosna” i jednocześnie „czerwony”.
class ItemFilter {
  const ItemFilter({
    this.slot,
    this.styles = const {},
    this.seasons = const {},
    this.colors = const {},
  });

  final Slot? slot;
  final Set<Style> styles;
  final Set<Season> seasons;
  final Set<ItemColor> colors;

  /// Liczba wybranych tagów, bez części garderoby.
  int get tagCount => styles.length + seasons.length + colors.length;

  bool get isEmpty => slot == null && tagCount == 0;

  bool matches(Item item) {
    bool any<T>(Set<T> wanted, Set<T> actual) =>
        wanted.isEmpty || wanted.any(actual.contains);
    return (slot == null || item.slots.contains(slot)) &&
        any(styles, item.styles) &&
        any(seasons, item.seasons) &&
        any(colors, item.colors);
  }

  ItemFilter withSlot(Slot? slot) =>
      ItemFilter(slot: slot, styles: styles, seasons: seasons, colors: colors);
}
