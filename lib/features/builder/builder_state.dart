import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/db/database.dart';
import '../../data/providers.dart';
import '../../data/repositories/outfits_repository.dart';
import '../../domain/body.dart';
import '../../domain/tags.dart';
import '../../shared/filters/item_filter.dart';

class BuilderState {
  const BuilderState({
    this.selected = const {},
    this.locked = const {},
    this.filter = const ItemFilter(),
    this.pinned = const {},
    this.look,
  });

  /// Id wybranej rzeczy; brak wpisu oznacza ubranie ze zdjęcia bazowego.
  final Map<Slot, String> selected;

  /// Sekcje pomijane przy losowaniu.
  final Set<Slot> locked;
  final ItemFilter filter;

  /// Rzeczy założone w chwili zmiany filtra. Zostają na liście, nawet gdy
  /// do niego nie pasują, żeby filtr nie rozbierał sylwetki.
  final Set<String> pinned;

  /// Look otwarty do edycji.
  final Look? look;

  BuilderState copyWith({
    Map<Slot, String>? selected,
    Set<Slot>? locked,
    ItemFilter? filter,
    Set<String>? pinned,
  }) => BuilderState(
    selected: selected ?? this.selected,
    locked: locked ?? this.locked,
    filter: filter ?? this.filter,
    pinned: pinned ?? this.pinned,
    look: look,
  );
}

final builderProvider = NotifierProvider<BuilderController, BuilderState>(
  BuilderController.new,
);

/// Rzeczy do przewijania w każdej sekcji. Sukienka jest w sekcji góry.
final lanesProvider = Provider<Map<Slot, List<Item>>>((ref) {
  final state = ref.watch(builderProvider);
  final items = ref.watch(itemsProvider).value ?? const [];
  final archived = ref.watch(archivedItemsProvider).value ?? const [];
  // Look może zawierać rzecz, która trafiła już do archiwum.
  final inLook = {...?state.look?.items.values.map((item) => item.id)};
  final available = [
    for (final item in items)
      if (state.pinned.contains(item.id) || state.filter.matches(item)) item,
    for (final item in archived)
      if (inLook.contains(item.id)) item,
  ];
  return {
    for (final lane in bodyLanes)
      lane: [
        for (final item in available)
          if (item.cropTop != null && item.slots.first == lane) item,
      ],
  };
});

/// Rzeczy, które faktycznie widać na sylwetce, czyli treść looku.
final wornProvider = Provider<Map<Slot, Item>>((ref) {
  final selected = ref.watch(builderProvider.select((s) => s.selected));
  final worn = {
    for (final MapEntry(key: lane, value: items)
        in ref.watch(lanesProvider).entries)
      for (final item in items)
        if (item.id == selected[lane]) lane: item,
  };
  if (worn[Slot.top]?.slots.contains(Slot.bottom) ?? false) {
    worn.remove(Slot.bottom);
  }
  return worn;
});

class BuilderController extends Notifier<BuilderState> {
  @override
  BuilderState build() => const BuilderState();

  /// Null wraca do ubrania ze zdjęcia bazowego.
  void select(Slot lane, String? itemId) {
    if (state.selected[lane] == itemId) return;
    final selected = {...state.selected}..remove(lane);
    if (itemId != null) selected[lane] = itemId;
    state = state.copyWith(selected: selected);
  }

  void toggleLock(Slot lane) => state = state.copyWith(
    locked: state.locked.contains(lane)
        ? ({...state.locked}..remove(lane))
        : {...state.locked, lane},
  );

  void setFilter(ItemFilter filter) => state = state.copyWith(
    filter: filter,
    pinned: state.selected.values.toSet(),
  );

  void open(Look look) {
    final selected = look.items.map((slot, item) => MapEntry(slot, item.id));
    state = BuilderState(
      selected: selected,
      filter: state.filter,
      pinned: selected.values.toSet(),
      look: look,
    );
  }

  /// Kończy edycję looku; ubrania zostają na sylwetce.
  void closeLook() => state = BuilderState(
    selected: state.selected,
    locked: state.locked,
    filter: state.filter,
    pinned: state.pinned,
  );

  /// Losuje z [lanes] rzeczy pasujące do filtra w niezablokowanych sekcjach.
  void shuffle(Map<Slot, List<Item>> lanes) {
    final random = Random();
    final selected = {...state.selected};
    for (final MapEntry(key: lane, value: items) in lanes.entries) {
      if (state.locked.contains(lane)) continue;
      final options = [
        for (final item in items)
          if (!item.archived &&
              state.filter.matches(item) &&
              // Sukienka zakryłaby zablokowany dół.
              !(lane == Slot.top &&
                  state.locked.contains(Slot.bottom) &&
                  item.slots.contains(Slot.bottom)))
            item.id,
      ];
      if (options.length > 1) options.remove(selected[lane]);
      if (options.isNotEmpty) {
        selected[lane] = options[random.nextInt(options.length)];
      }
    }
    state = state.copyWith(selected: selected);
  }
}
