import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/data/images.dart';
import 'package:szafa/data/repositories/items_repository.dart';
import 'package:szafa/domain/item_draft.dart';
import 'package:szafa/domain/tags.dart';

void main() {
  late Directory root;
  late File source;
  late AppDatabase db;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('szafa_test');
    source = await File('${root.path}/source.jpg').writeAsString('zdjęcie');
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
    await root.delete(recursive: true);
  });

  Future<void> copy(String from, String to, int side) => File(from).copy(to);

  List<File> savedFiles() {
    final items = Directory('${root.path}/items');
    return items.existsSync()
        ? items.listSync().whereType<File>().toList()
        : [];
  }

  test('zapisuje tagi, zdjęcie i miniaturę', () async {
    final images = ImageStore(root, compress: copy);
    final repository = ItemsRepository(db, images);

    await repository.add(
      const ItemDraft(
        slots: {Slot.bottom, Slot.top},
        styles: {Style.evening},
        seasons: {Season.summer, Season.spring},
        colors: {ItemColor.navy},
        name: '  Kombinezon ',
      ),
      photoPath: source.path,
    );

    final item = (await repository.watchAll().first).single;
    expect(item.name, 'Kombinezon');
    expect(item.slots, {Slot.top, Slot.bottom});
    expect(item.styles, {Style.evening});
    expect(item.seasons, {Season.spring, Season.summer});
    expect(item.colors, {ItemColor.navy});
    expect(item.photoPath, 'items/${item.id}.jpg');
    expect(images.photo(item.photoPath).existsSync(), isTrue);
    expect(images.thumb(item.id).existsSync(), isTrue);
  });

  test('najnowsze są pierwsze, a zarchiwizowane ukryte', () async {
    final repository = ItemsRepository(db, ImageStore(root, compress: copy));
    for (final name in ['A', 'B', 'C']) {
      await repository.add(
        ItemDraft(slots: const {Slot.top}, name: name),
        photoPath: source.path,
      );
    }
    await (db.update(db.items)..where((i) => i.name.equals('B'))).write(
      const ItemsCompanion(archived: Value(true)),
    );

    final items = await repository.watchAll().first;
    expect(items.map((item) => item.name), ['C', 'A']);
  });

  test('błąd miniatury nie zostawia plików ani wpisu', () async {
    final repository = ItemsRepository(
      db,
      ImageStore(
        root,
        compress: (from, to, side) async {
          if (to.endsWith('_thumb.jpg')) throw const FileSystemException();
          await File(from).copy(to);
        },
      ),
    );

    await expectLater(
      repository.add(
        const ItemDraft(slots: {Slot.top}),
        photoPath: source.path,
      ),
      throwsA(isA<FileSystemException>()),
    );
    expect(savedFiles(), isEmpty);
    expect(await repository.watchAll().first, isEmpty);
  });

  test('błąd bazy usuwa zapisane zdjęcia', () async {
    final repository = ItemsRepository(db, ImageStore(root, compress: copy));
    await db.customStatement('DROP TABLE items');

    await expectLater(
      repository.add(
        const ItemDraft(slots: {Slot.top}),
        photoPath: source.path,
      ),
      throwsA(anything),
    );
    expect(savedFiles(), isEmpty);
  });
}
