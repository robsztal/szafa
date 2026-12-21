import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/body.dart';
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

  /// Zapisuje jedno zdjęcie sylwetki i po jednej rzeczy na każdy [pieces].
  Future<void> addFromPose(
    String photoPath,
    BodyLines lines,
    Set<Piece> pieces,
  ) => _withPose(
    photoPath,
    (id, savedPath) => _db.batch(
      (batch) => batch.insertAll(_db.items, [
        for (final piece in pieces)
          ItemsCompanion.insert(
            id: const Uuid().v4(),
            slots: piece.slots,
            styles: const {},
            seasons: const {},
            colors: const {},
            photoPath: savedPath,
            cropTop: Value(piece.start(lines)),
            cropBottom: Value(piece.end(lines)),
            createdAt: DateTime.now(),
          ),
      ]),
    ),
  );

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
