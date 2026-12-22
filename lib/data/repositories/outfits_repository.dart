import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/tags.dart';
import '../db/database.dart';

/// Zapisany look. Sekcja bez wpisu to ubranie ze zdjęcia bazowego.
class Look {
  const Look({required this.outfit, required this.items});

  final Outfit outfit;

  /// Rzeczy, także zarchiwizowane; sukienka jest tylko w sekcji góry.
  final Map<Slot, Item> items;
}

class OutfitsRepository {
  OutfitsRepository(this._db);

  final AppDatabase _db;

  /// Looki od najnowszego.
  Stream<List<Look>> watchAll() {
    final query =
        _db.select(_db.outfits).join([
          innerJoin(
            _db.outfitItems,
            _db.outfitItems.outfitId.equalsExp(_db.outfits.id),
          ),
          innerJoin(_db.items, _db.items.id.equalsExp(_db.outfitItems.itemId)),
        ])..orderBy([
          OrderingTerm.desc(_db.outfits.createdAt),
          OrderingTerm.desc(_db.outfits.rowId),
        ]);
    return query.watch().map((rows) {
      final looks = <String, Look>{};
      for (final row in rows) {
        final outfit = row.readTable(_db.outfits);
        final look = looks[outfit.id] ??= Look(outfit: outfit, items: {});
        look.items[row.readTable(_db.outfitItems).slot] = row.readTable(
          _db.items,
        );
      }
      return looks.values.toList();
    });
  }

  /// Zapisuje nowy look albo, gdy podano [id], zmienia istniejący.
  Future<void> save({
    String? id,
    String? name,
    required Map<Slot, String> items,
  }) => _db.transaction(() async {
    final trimmed = name?.trim() ?? '';
    final savedName = Value(trimmed.isEmpty ? null : trimmed);
    final outfitId = id ?? const Uuid().v4();
    if (id == null) {
      await _db
          .into(_db.outfits)
          .insert(
            OutfitsCompanion.insert(
              id: outfitId,
              name: savedName,
              createdAt: DateTime.now(),
            ),
          );
    } else {
      await (_db.update(_db.outfits)..where((o) => o.id.equals(id))).write(
        OutfitsCompanion(name: savedName),
      );
      await (_db.delete(
        _db.outfitItems,
      )..where((o) => o.outfitId.equals(id))).go();
    }
    await _db.batch(
      (batch) => batch.insertAll(_db.outfitItems, [
        for (final MapEntry(key: slot, value: itemId) in items.entries)
          OutfitItemsCompanion.insert(
            outfitId: outfitId,
            itemId: itemId,
            slot: slot,
          ),
      ]),
    );
  });

  /// Usuwa look; rzeczy zostają w szafie.
  Future<void> delete(String id) =>
      (_db.delete(_db.outfits)..where((o) => o.id.equals(id))).go();
}
