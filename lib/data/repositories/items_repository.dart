import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/body.dart';
import '../../domain/item_tags.dart';
import '../db/database.dart';
import '../images.dart';

class ItemsRepository {
  ItemsRepository(this._db, this._images);

  final AppDatabase _db;
  final ImageStore _images;

  /// Rzeczy w szafie albo w archiwum, od najnowszej.
  Stream<List<Item>> watchAll({bool archived = false}) {
    final query = _db.select(_db.items)
      ..where((item) => item.archived.equals(archived))
      ..orderBy([
        (item) => OrderingTerm.desc(item.createdAt),
        (item) => OrderingTerm.desc(item.rowId),
      ]);
    return query.watch();
  }

  /// Aktualne zdjęcie bazowe albo null przed pierwszą konfiguracją.
  Stream<PoseTemplate?> watchTemplate() {
    final query = _db.select(_db.poseTemplates)
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
        (t) => OrderingTerm.desc(t.rowId),
      ])
      ..limit(1);
    return query.watchSingleOrNull();
  }

  Future<void> saveTemplate(String photoPath, BodyLines lines) => _withPose(
    photoPath,
    (id, savedPath) => _db
        .into(_db.poseTemplates)
        .insert(
          PoseTemplatesCompanion.insert(
            id: id,
            photoPath: savedPath,
            neck: lines.neck,
            waist: lines.waist,
            ankles: lines.ankles,
            createdAt: DateTime.now(),
          ),
        ),
  );

  /// Zapisuje jedno zdjęcie sylwetki i po jednej rzeczy na każdy fragment.
  Future<void> addFromPose(
    String photoPath,
    BodyLines lines,
    Map<Piece, ItemTags> pieces,
  ) => _withPose(
    photoPath,
    (id, savedPath) => _db.batch(
      (batch) => batch.insertAll(_db.items, [
        for (final MapEntry(key: piece, value: tags) in pieces.entries)
          ItemsCompanion.insert(
            id: const Uuid().v4(),
            slots: piece.slots,
            styles: tags.styles,
            seasons: tags.seasons,
            colors: tags.colors,
            name: Value(_cleanName(tags.name)),
            photoPath: savedPath,
            cropTop: Value(piece.start(lines)),
            cropBottom: Value(piece.end(lines)),
            createdAt: DateTime.now(),
          ),
      ]),
    ),
  );

  /// Zmienia opis rzeczy, a przy zdjęciu sylwetki także jej pasek.
  Future<void> update(
    String id,
    ItemTags tags, {
    double? cropTop,
    double? cropBottom,
  }) => _write(
    id,
    ItemsCompanion(
      name: Value(_cleanName(tags.name)),
      styles: Value(tags.styles),
      seasons: Value(tags.seasons),
      colors: Value(tags.colors),
      cropTop: Value.absentIfNull(cropTop),
      cropBottom: Value.absentIfNull(cropBottom),
    ),
  );

  Future<void> setArchived(String id, {required bool archived}) =>
      _write(id, ItemsCompanion(archived: Value(archived)));

  Future<void> _write(String id, ItemsCompanion changes) => (_db.update(
    _db.items,
  )..where((item) => item.id.equals(id))).write(changes);

  static String? _cleanName(String? name) {
    final trimmed = name?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _withPose(
    String photoPath,
    Future<void> Function(String id, String savedPath) insert,
  ) async {
    final id = const Uuid().v4();
    final savedPath = await _images.savePose(id, photoPath);
    try {
      await insert(id, savedPath);
    } catch (_) {
      await _images.delete(savedPath);
      rethrow;
    }
  }
}
