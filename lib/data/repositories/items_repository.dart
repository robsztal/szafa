import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/item_draft.dart';
import '../db/database.dart';
import '../images.dart';

class ItemsRepository {
  ItemsRepository(this._db, this._images);

  final AppDatabase _db;
  final ImageStore _images;

  /// Rzeczy w szafie (bez zarchiwizowanych), od najnowszej.
  Stream<List<Item>> watchAll() {
    final query = _db.select(_db.items)
      ..where((item) => item.archived.not())
      ..orderBy([
        (item) => OrderingTerm.desc(item.createdAt),
        (item) => OrderingTerm.desc(item.rowId),
      ]);
    return query.watch();
  }

  Future<void> add(ItemDraft draft, {required String photoPath}) async {
    final id = const Uuid().v4();
    final name = draft.name?.trim() ?? '';
    final savedPath = await _images.save(id, photoPath);
    try {
      await _db
          .into(_db.items)
          .insert(
            ItemsCompanion.insert(
              id: id,
              name: Value(name.isEmpty ? null : name),
              slots: draft.slots,
              styles: draft.styles,
              seasons: draft.seasons,
              colors: draft.colors,
              photoPath: savedPath,
              createdAt: DateTime.now(),
            ),
          );
    } catch (_) {
      await _images.delete(id);
      rethrow;
    }
  }
}
