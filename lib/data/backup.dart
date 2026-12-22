import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' show Table, TableInfo;
import 'package:path/path.dart' as p;

import 'db/database.dart';
import 'images.dart';

enum BackupProblem {
  notBackup('To nie jest kopia zapasowa Szafy.'),
  newer('Ta kopia pochodzi z nowszej wersji aplikacji. Zaktualizuj Szafę.'),
  damaged('Kopia jest uszkodzona albo niepełna.');

  const BackupProblem(this.message);

  final String message;
}

class BackupException implements Exception {
  const BackupException(this.problem);

  final BackupProblem problem;

  @override
  String toString() => problem.message;
}

/// Kopia rozpakowana i sprawdzona, gotowa do przywrócenia.
class OpenedBackup {
  OpenedBackup._(this._directory, this._files, this._content, this.createdAt);

  final Directory _directory;
  final List<String> _files;
  final _Content _content;
  final DateTime createdAt;

  int get itemCount => _content.items.length;
  int get lookCount => _content.outfits.length;

  Future<void> close() async {
    if (await _directory.exists()) await _directory.delete(recursive: true);
  }
}

/// Cała szafa w jednym pliku ZIP: baza, zdjęcia i maski.
class BackupService {
  BackupService(this._db, this._images);

  final AppDatabase _db;
  final ImageStore _images;

  static const _format = 1;
  static const _manifestName = 'szafa.json';
  static const _databaseName = 'szafa.sqlite';

  /// Tworzy plik we własnym katalogu tymczasowym. Po użyciu usuń go
  /// przez [discard].
  Future<File> create() async {
    final directory = await Directory.systemTemp.createTemp('szafa_kopia');
    try {
      // Spójna migawka, nawet gdy baza jest właśnie używana.
      final database = p.join(directory.path, _databaseName);
      await _db.customStatement('VACUUM INTO ?', [database]);
      final files = [
        for (final path in (await _Content.read(_db)).files)
          if (await _images.file(path).exists()) path,
      ];
      final now = DateTime.now();
      final manifest = jsonEncode({
        'format': _format,
        'schema': _db.schemaVersion,
        'createdAt': now.toIso8601String(),
        'files': files,
      });
      final day = now.toIso8601String().substring(0, 10);
      final target = p.join(directory.path, 'szafa-$day.zip');
      final root = _images.root.path;
      await Isolate.run(() => _pack(target, manifest, database, root, files));
      return File(target);
    } catch (_) {
      await directory.delete(recursive: true);
      rethrow;
    }
  }

  Future<void> discard(File backup) async {
    if (await backup.parent.exists()) {
      await backup.parent.delete(recursive: true);
    }
  }

  static void _pack(
    String target,
    String manifest,
    String database,
    String root,
    List<String> files,
  ) {
    final zip = ZipFileEncoder()..create(target);
    try {
      zip
        ..addArchiveFile(ArchiveFile.string(_manifestName, manifest))
        ..addFileSync(File(database), _databaseName);
      for (final path in files) {
        // Zdjęcia są już skompresowane.
        zip.addFileSync(File(p.join(root, path)), path, ZipFileEncoder.store);
      }
    } finally {
      zip.closeSync();
    }
  }

  /// Rozpakowuje i sprawdza kopię, nie zmieniając szafy.
  /// Rzuca [BackupException], gdy pliku nie da się przywrócić.
  Future<OpenedBackup> open(String zipPath) async {
    final directory = await Directory.systemTemp.createTemp('szafa_import');
    try {
      final target = directory.path;
      final schema = _db.schemaVersion;
      final (createdAt, files) = await Isolate.run(
        () => _unpack(zipPath, target, schema),
      );
      final content = await _readDatabase(File(p.join(target, _databaseName)));
      return OpenedBackup._(directory, files, content, createdAt);
    } catch (_) {
      await directory.delete(recursive: true);
      rethrow;
    }
  }

  static (DateTime, List<String>) _unpack(
    String zipPath,
    String target,
    int schema,
  ) {
    final input = InputFileStream(zipPath);
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input);
      } on FileSystemException {
        rethrow;
      } catch (_) {
        throw const BackupException(BackupProblem.notBackup);
      }
      final manifestFile = archive.findFile(_manifestName);
      if (manifestFile == null) {
        throw const BackupException(BackupProblem.notBackup);
      }
      try {
        final manifest = jsonDecode(utf8.decode(manifestFile.readBytes()!));
        if (manifest case {
          'format': final int format,
          'schema': final int backupSchema,
          'createdAt': final String createdAt,
          'files': final List<Object?> listed,
        }) {
          if (format > _format || backupSchema > schema) {
            throw const BackupException(BackupProblem.newer);
          }
          final files = listed.cast<String>().toList();
          // Nazwy z pliku nie mogą wskazać miejsca poza katalogiem zdjęć.
          if (!files.every(_isPhotoPath)) {
            throw const BackupException(BackupProblem.damaged);
          }
          for (final name in [_databaseName, ...files]) {
            _extract(archive.findFile(name), File(p.join(target, name)));
          }
          return (DateTime.parse(createdAt), files);
        }
        throw const BackupException(BackupProblem.damaged);
      } on BackupException {
        rethrow;
      } on FileSystemException {
        // Na przykład brak miejsca; sama kopia może być dobra.
        rethrow;
      } catch (_) {
        throw const BackupException(BackupProblem.damaged);
      }
    } finally {
      input.closeSync();
    }
  }

  static void _extract(ArchiveFile? entry, File target) {
    final bytes = entry?.readBytes();
    if (bytes == null || getCrc32(bytes) != entry!.crc32) {
      throw const BackupException(BackupProblem.damaged);
    }
    target.parent.createSync(recursive: true);
    target.writeAsBytesSync(bytes, flush: true);
    entry.clear();
  }

  static Future<_Content> _readDatabase(File file) async {
    final db = AppDatabase.file(file);
    try {
      // Otwarcie podnosi starszą kopię do obecnego schematu.
      final content = await _Content.read(db);
      if (content.files.every(_isPhotoPath)) return content;
    } catch (_) {
      // Każdy błąd odczytu oznacza to samo: tej bazy nie da się użyć.
    } finally {
      await db.close();
    }
    throw const BackupException(BackupProblem.damaged);
  }

  static bool _isPhotoPath(String path) =>
      RegExp(r'^(poses|items)/[\w-]+(\.\w+)+$').hasMatch(path);

  /// Zastępuje całą szafę zawartością kopii.
  Future<void> restore(OpenedBackup backup) async {
    // Nazwy plików są losowe, więc te same nazwy to te same zdjęcia. Błąd
    // w tym miejscu zostawia dotychczasową szafę nietkniętą.
    for (final path in backup._files) {
      final target = _images.file(path);
      await target.parent.create(recursive: true);
      await File(p.join(backup._directory.path, path)).rename(target.path);
    }
    final old = await _Content.read(_db);
    await backup._content.replaceIn(_db);
    for (final path in old.files.difference(backup._content.files)) {
      try {
        await _images.delete(path);
      } on FileSystemException {
        // Zbędny plik nie psuje przywróconej szafy.
      }
    }
  }
}

/// Wszystkie wiersze bazy.
class _Content {
  _Content(
    this.items,
    this.outfits,
    this.outfitItems,
    this.templates,
    this.photos,
  );

  static Future<_Content> read(AppDatabase db) => db.transaction(
    () async => _Content(
      await db.select(db.items).get(),
      await db.select(db.outfits).get(),
      await db.select(db.outfitItems).get(),
      await db.select(db.poseTemplates).get(),
      await db.select(db.posePhotos).get(),
    ),
  );

  final List<Item> items;
  final List<Outfit> outfits;
  final List<OutfitItem> outfitItems;
  final List<PoseTemplate> templates;
  final List<PosePhoto> photos;

  Set<String> get files => {
    for (final item in items) ...[item.photoPath, ?item.cutoutPath],
    for (final outfit in outfits) ?outfit.photoPath,
    for (final template in templates) template.photoPath,
    for (final photo in photos) ...[photo.path, ?photo.maskPath],
  };

  Future<void> replaceIn(AppDatabase db) => db.transaction(() async {
    for (final table in <TableInfo<Table, Object?>>[
      db.outfitItems,
      db.outfits,
      db.items,
      db.poseTemplates,
      db.posePhotos,
    ]) {
      await db.delete(table).go();
    }
    await db.batch(
      (batch) => batch
        ..insertAll(db.items, items)
        ..insertAll(db.outfits, outfits)
        ..insertAll(db.outfitItems, outfitItems)
        ..insertAll(db.poseTemplates, templates)
        ..insertAll(db.posePhotos, photos),
    );
  });
}
