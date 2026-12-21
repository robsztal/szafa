import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/data/images.dart';
import 'package:szafa/data/repositories/items_repository.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/tags.dart';

void main() {
  const lines = BodyLines(neck: 0.2, waist: 0.5, ankles: 0.9);
  late Directory root;
  late File source;
  late AppDatabase db;
  late ImageStore images;
  late ItemsRepository repository;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('szafa_test');
    source = await File('${root.path}/source.jpg').writeAsString('zdjęcie');
    db = AppDatabase(NativeDatabase.memory());
    images = ImageStore(root, compress: (from, to, _) => File(from).copy(to));
    repository = ItemsRepository(db, images);
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  List<File> savedFiles() {
    final poses = Directory('${root.path}/poses');
    return poses.existsSync()
        ? poses.listSync().whereType<File>().toList()
        : [];
  }

  test('jedno zdjęcie daje kilka rzeczy z własnymi paskami', () async {
    await repository.addFromPose(source.path, lines, {Piece.top, Piece.feet});

    final items = await repository.watchAll().first;
    final top = items.singleWhere((i) => i.slots.contains(Slot.top));
    final feet = items.singleWhere((i) => i.slots.contains(Slot.feet));
    expect((top.cropTop, top.cropBottom), (0.2, 0.5));
    expect((feet.cropTop, feet.cropBottom), (0.9, 1.0));
    expect(top.photoPath, feet.photoPath);
    expect(images.file(top.photoPath).existsSync(), isTrue);
    expect(savedFiles(), hasLength(1));
  });

  test('sukienka zajmuje górę i dół', () async {
    await repository.addFromPose(source.path, lines, {Piece.onePiece});
    final item = (await repository.watchAll().first).single;
    expect(item.slots, {Slot.top, Slot.bottom});
    expect((item.cropTop, item.cropBottom), (0.2, 0.9));
  });

  test('obowiązuje najnowsze zdjęcie bazowe', () async {
    expect(await repository.watchTemplate().first, isNull);
    await repository.saveTemplate(source.path, BodyLines.initial);
    await repository.saveTemplate(source.path, lines);
    final template = (await repository.watchTemplate().first)!;
    expect((template.neck, template.waist, template.ankles), (0.2, 0.5, 0.9));
  });

  test('zarchiwizowane rzeczy są ukryte', () async {
    await repository.addFromPose(source.path, lines, {Piece.top});
    await db
        .update(db.items)
        .write(const ItemsCompanion(archived: Value(true)));
    expect(await repository.watchAll().first, isEmpty);
  });

  test('błąd bazy usuwa zapisane zdjęcie', () async {
    await db.customStatement('DROP TABLE items');
    await expectLater(
      repository.addFromPose(source.path, lines, {Piece.top}),
      throwsA(anything),
    );
    expect(savedFiles(), isEmpty);
  });
}
