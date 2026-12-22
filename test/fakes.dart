import 'dart:async';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/app/app.dart';
import 'package:szafa/data/backup.dart';
import 'package:szafa/data/color_suggester.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/data/mirror_photo.dart';
import 'package:szafa/data/pose_analyzer.dart';
import 'package:szafa/data/providers.dart';
import 'package:szafa/data/repositories/items_repository.dart';
import 'package:szafa/data/repositories/outfits_repository.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/item_tags.dart';
import 'package:szafa/domain/pose.dart';
import 'package:szafa/domain/tags.dart';
import 'package:szafa/features/backup/backup_files.dart';
import 'package:szafa/features/capture/photo_source.dart';

/// Szafa w pamięci; pierwsze [failures] zapisów rzeczy kończy się błędem.
class FakeItemsRepository implements ItemsRepository {
  FakeItemsRepository({this.failures = 0, bool withTemplate = false}) {
    if (withTemplate) _setTemplate('baza.jpg', BodyLines.initial);
  }

  int failures;
  PoseTemplate? template;
  final items = <Item>[];
  final photos = <String, PosePhoto>{};
  final _changes = StreamController<void>.broadcast();

  void _setTemplate(String photoPath, BodyLines lines) {
    template = PoseTemplate(
      id: photoPath,
      photoPath: photoPath,
      neck: lines.neck,
      waist: lines.waist,
      ankles: lines.ankles,
      createdAt: DateTime(2026),
    );
  }

  @override
  Stream<List<Item>> watchAll({bool archived = false}) async* {
    List<Item> current() => [
      for (final item in items)
        if (item.archived == archived) item,
    ];
    yield current();
    yield* _changes.stream.map((_) => current());
  }

  void _replace(String id, Item Function(Item) change) {
    final index = items.indexWhere((item) => item.id == id);
    items[index] = change(items[index]);
    _changes.add(null);
  }

  @override
  Future<void> update(
    String id,
    ItemTags tags, {
    double? cropTop,
    double? cropBottom,
  }) async => _replace(
    id,
    (item) => item.copyWith(
      name: Value(tags.name),
      styles: tags.styles,
      seasons: tags.seasons,
      colors: tags.colors,
      cropTop: Value(cropTop),
      cropBottom: Value(cropBottom),
    ),
  );

  @override
  Future<void> setArchived(String id, {required bool archived}) async =>
      _replace(id, (item) => item.copyWith(archived: archived));

  @override
  Stream<PoseTemplate?> watchTemplate() async* {
    yield template;
    yield* _changes.stream.map((_) => template);
  }

  void setPose(String path, Joints joints, {String? maskPath}) =>
      photos[path] = PosePhoto(
        path: path,
        maskPath: maskPath,
        analyzed: true,
        joints: encodeJoints(joints),
        scale: 1,
        dx: 0,
        dy: 0,
      );

  @override
  Stream<Map<String, PosePhoto>> watchPhotos() async* {
    yield {...photos};
    yield* _changes.stream.map((_) => {...photos});
  }

  @override
  Future<void> setAdjustment(String path, Placement adjustment) async {
    if (!photos.containsKey(path)) setPose(path, const {});
    photos[path] = photos[path]!.copyWith(
      scale: adjustment.scale,
      dx: adjustment.dx,
      dy: adjustment.dy,
    );
    _changes.add(null);
  }

  @override
  Future<void> analyzeMissing() async {}

  @override
  Future<void> saveTemplate(String photoPath, BodyLines lines) async {
    _setTemplate(photoPath, lines);
    _changes.add(null);
  }

  @override
  Future<void> addFromPose(
    String photoPath,
    BodyLines lines,
    Map<Piece, ItemTags> pieces,
  ) async {
    if (failures > 0) {
      failures--;
      throw const FileSystemException('brak miejsca');
    }
    for (final MapEntry(key: piece, value: tags) in pieces.entries) {
      items.insert(
        0,
        Item(
          id: '${items.length}',
          slots: piece.slots,
          name: tags.name,
          styles: tags.styles,
          seasons: tags.seasons,
          colors: tags.colors,
          photoPath: photoPath,
          cropTop: piece.start(lines),
          cropBottom: piece.end(lines),
          favorite: false,
          archived: false,
          createdAt: DateTime(2026),
        ),
      );
    }
    _changes.add(null);
  }
}

class FakeOutfitsRepository implements OutfitsRepository {
  FakeOutfitsRepository(this._wardrobe);

  final FakeItemsRepository _wardrobe;
  final looks = <Look>[];
  final _changes = StreamController<void>.broadcast();
  int _nextId = 0;

  @override
  Stream<List<Look>> watchAll() async* {
    yield [...looks];
    yield* _changes.stream.map((_) => [...looks]);
  }

  @override
  Future<void> save({
    String? id,
    String? name,
    required Map<Slot, String> items,
  }) async {
    final look = Look(
      outfit: Outfit(
        id: id ?? 'look${_nextId++}',
        name: (name ?? '').isEmpty ? null : name,
        createdAt: DateTime(2026),
      ),
      items: items.map(
        (slot, itemId) =>
            MapEntry(slot, _wardrobe.items.singleWhere((i) => i.id == itemId)),
      ),
    );
    final index = looks.indexWhere((l) => l.outfit.id == id);
    index < 0 ? looks.insert(0, look) : looks[index] = look;
    _changes.add(null);
  }

  @override
  Future<void> delete(String id) async {
    looks.removeWhere((look) => look.outfit.id == id);
    _changes.add(null);
  }
}

class FakePoseAnalyzer implements PoseAnalyzer {
  PoseAnalysis? result;
  int calls = 0;
  final remembered = <String, PoseAnalysis>{};

  @override
  void remember(String path, PoseAnalysis analysis) =>
      remembered[path] = analysis;

  @override
  Future<PoseAnalysis?> analyze(String path) async {
    calls++;
    return result;
  }
}

class FakeMirrorProcessor implements MirrorProcessor {
  MirrorPhoto result = const MirrorPhoto(
    flipped: 'odwrocone.lustro.png',
    repaired: 'odbite.lustro.png',
  );

  @override
  Future<MirrorPhoto> process(String photoPath) async => result;
}

class FakeColorSuggester implements ColorSuggester {
  Map<Piece, Set<ItemColor>> result = const {};

  @override
  Future<Map<Piece, Set<ItemColor>>> suggest(
    String photoPath,
    BodyLines lines,
    Set<Piece> pieces,
  ) async => result;
}

class FakeBackupFiles implements BackupFiles {
  FakeBackupFiles({this.toPick});

  final String? toPick;
  File? shared;

  @override
  Future<bool> share(File backup, Rect origin) async {
    shared = backup;
    return true;
  }

  @override
  Future<String?> pick() async => toPick;

  @override
  Future<void> discardPicked(String path) async {}
}

class FakePhotoSource implements PhotoSource {
  @override
  Future<String?> pickPose() async => 'sylwetka.jpg';
}

Future<void> pumpApp(
  WidgetTester tester, {
  FakeItemsRepository? repository,
  FakeOutfitsRepository? outfits,
  FakePoseAnalyzer? analyzer,
  FakeColorSuggester? colors,
  FakeMirrorProcessor? mirror,
  BackupService? backup,
  BackupFiles? backupFiles,
}) async {
  final wardrobe = repository ?? FakeItemsRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentsDirectoryProvider.overrideWithValue(Directory('brak')),
        itemsRepositoryProvider.overrideWithValue(wardrobe),
        outfitsRepositoryProvider.overrideWithValue(
          outfits ?? FakeOutfitsRepository(wardrobe),
        ),
        poseAnalyzerProvider.overrideWithValue(analyzer ?? FakePoseAnalyzer()),
        colorSuggesterProvider.overrideWithValue(
          colors ?? FakeColorSuggester(),
        ),
        mirrorProcessorProvider.overrideWithValue(
          mirror ?? FakeMirrorProcessor(),
        ),
        if (backup != null) backupProvider.overrideWithValue(backup),
        backupFilesProvider.overrideWithValue(backupFiles ?? FakeBackupFiles()),
        // W testach nie ma aparatu, jak na symulatorze: działa galeria.
        availableCamerasProvider.overrideWithValue(() async => []),
        photoSourceProvider.overrideWithValue(FakePhotoSource()),
      ],
      child: const SzafaApp(),
    ),
  );
  await tester.pumpAndSettle();
}
