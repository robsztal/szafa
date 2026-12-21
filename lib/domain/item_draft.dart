import 'tags.dart';

/// Tagi wybrane w formularzu, zanim rzecz trafi do bazy.
class ItemDraft {
  const ItemDraft({
    required this.slots,
    this.styles = const {},
    this.seasons = const {},
    this.colors = const {},
    this.name,
  });

  final Set<Slot> slots;
  final Set<Style> styles;
  final Set<Season> seasons;
  final Set<ItemColor> colors;
  final String? name;
}
