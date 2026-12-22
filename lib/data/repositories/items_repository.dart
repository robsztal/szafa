import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:uuid/uuid.dart';

import '../../domain/body.dart';
import '../../domain/item_tags.dart';
import '../../domain/pose.dart';
import '../db/database.dart';
import '../images.dart';
import '../pose_analyzer.dart';

class ItemsRepository {
  ItemsRepository(this._db, this._images, this._analyzer);

  final AppDatabase _db;
  final ImageStore _images;
  final PoseAnalyzer _analyzer;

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

  /// Analiza i położenie zdjęć sylwetki, według ścieżki zdjęcia.
  Stream<Map<String, PosePhoto>> watchPhotos() => _db
      .select(_db.posePhotos)
      .watch()
      .map((photos) => {for (final photo in photos) photo.path: photo});

  /// Ręczna poprawka położenia; dotyczy wszystkich rzeczy z tego zdjęcia.
  Future<void> setAdjustment(String path, Placement adjustment) => _db
      .into(_db.posePhotos)
      .insert(
        PosePhotosCompanion.insert(
          path: path,
          analyzed: false,
          scale: Value(adjustment.scale),
          dx: Value(adjustment.dx),
          dy: Value(adjustment.dy),
        ),
        onConflict: DoUpdate(
          (_) => PosePhotosCompanion(
            scale: Value(adjustment.scale),
            dx: Value(adjustment.dx),
            dy: Value(adjustment.dy),
          ),
        ),
      );

  /// Analizuje zdjęcia zapisane, zanim pojawiło się wycinanie postaci,
  /// i te, przy których analiza się nie udała.
  Future<void> analyzeMissing() async {
    final done = {
      for (final photo in await _db.select(_db.posePhotos).get())
        if (photo.analyzed) photo.path,
    };
    final paths = {
      for (final template in await _db.select(_db.poseTemplates).get())
        template.photoPath,
      for (final item in await _db.select(_db.items).get())
        if (item.cropTop != null) item.photoPath,
    }.difference(done);
    for (final path in paths) {
      final analysis = await _analyzer.analyze(_images.file(path).path);
      if (analysis != null) await _saveAnalysis(path, analysis);
    }
  }

  Future<void> _saveAnalysis(String path, PoseAnalysis analysis) async {
    final png = analysis.maskPng;
    final maskPath = png == null ? null : await _images.saveMask(path, png);
    final result = PosePhotosCompanion.insert(
      path: path,
      analyzed: true,
      maskPath: Value(maskPath),
      joints: Value(encodeJoints(analysis.joints)),
    );
    await _db
        .into(_db.posePhotos)
        .insert(result, onConflict: DoUpdate((_) => result));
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
    // Rzecz jest już zapisana. Nieudaną analizę powtórzy [analyzeMissing].
    try {
      final analysis = await _analyzer.analyze(photoPath);
      if (analysis != null) await _saveAnalysis(savedPath, analysis);
    } on Exception catch (error) {
      debugPrint('Analiza zdjęcia nie została zapisana: $error');
    }
  }
}
