import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/data/backup.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/data/images.dart';
import 'package:szafa/data/pose_analyzer.dart';
import 'package:szafa/data/repositories/items_repository.dart';
import 'package:szafa/data/repositories/outfits_repository.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/item_tags.dart';
import 'package:szafa/domain/pose.dart';
import 'package:szafa/domain/tags.dart';

import '../fakes.dart';

class _Phone {
  _Phone(this.root)
    : db = AppDatabase(NativeDatabase.memory()),
      images = ImageStore(root, compress: (from, to, _) => File(from).copy(to));

  final Directory root;
  final AppDatabase db;
  final ImageStore images;
  final analyzer = FakePoseAnalyzer()
    ..result = PoseAnalysis(
      joints: const {},
      maskPng: Uint8List.fromList([1, 2, 3]),
    );

  late final items = ItemsRepository(db, images, analyzer);
  late final looks = OutfitsRepository(db);
  late final backup = BackupService(db, images);

  Future<void> add(String name) async {
    final photo = await File('${root.path}/$name.src').writeAsString(name);
    await items.addFromPose(photo.path, BodyLines.initial, {
      Piece.top: ItemTags(name: name, colors: const {ItemColor.red}),
    });
  }

  Set<String> get files => {
    for (final file in Directory('${root.path}/poses').listSync())
      'poses/${file.uri.pathSegments.last}',
  };
}

void main() {
  // Każda baza ma tu własny plik.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;
  late _Phone old;
  late _Phone fresh;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('szafa_test');
    old = _Phone(await Directory('${root.path}/stary').create());
    fresh = _Phone(await Directory('${root.path}/nowy').create());
    await old.add('Bluza');
    await old.add('Kurtka');
    final photo = await File('${root.path}/ja.jpg').writeAsString('ja');
    await old.items.saveTemplate(photo.path, BodyLines.initial);
    final [jacket, hoodie] = await old.items.watchAll().first;
    await old.items.setAdjustment(jacket.photoPath, const Placement(dx: 0.1));
    await old.looks.save(name: 'Spacer', items: {Slot.top: hoodie.id});
    await old.items.setArchived(jacket.id, archived: true);
  });

  tearDown(() async {
    await old.db.close();
    await fresh.db.close();
    await root.delete(recursive: true);
  });

  Future<File> save(Map<String, List<int>> files) {
    final archive = Archive();
    files.forEach(
      (name, bytes) => archive.addFile(ArchiveFile.bytes(name, bytes)),
    );
    return File('${root.path}/plik.zip')
        .writeAsBytes(ZipEncoder().encode(archive));
  }

  Future<Map<String, List<int>>> unzip(File zip) async => {
    for (final file in ZipDecoder().decodeBytes(await zip.readAsBytes()))
      file.name: file.readBytes()!,
  };

  Matcher fails(BackupProblem problem) => throwsA(
    isA<BackupException>().having((e) => e.problem, 'problem', problem),
  );

  test('kopia przenosi całą szafę i zastępuje poprzednią', () async {
    await fresh.add('Stara rzecz');
    final zip = await old.backup.create();
    final opened = await fresh.backup.open(zip.path);
    expect((opened.itemCount, opened.lookCount), (2, 1));
    // Samo otwarcie niczego nie zmienia.
    expect((await fresh.items.watchAll().first).single.name, 'Stara rzecz');

    await fresh.backup.restore(opened);
    await opened.close();
    await old.backup.discard(zip);
    expect(await zip.parent.exists(), isFalse);

    for (final archived in [false, true]) {
      expect(
        '${await fresh.items.watchAll(archived: archived).first}',
        '${await old.items.watchAll(archived: archived).first}',
      );
    }
    expect(
      '${await fresh.items.watchTemplate().first}',
      '${await old.items.watchTemplate().first}',
    );
    expect(
      '${await fresh.items.watchPhotos().first}',
      '${await old.items.watchPhotos().first}',
    );
    final look = (await fresh.looks.watchAll().first).single;
    expect(look.outfit.name, 'Spacer');
    expect(look.items[Slot.top]!.name, 'Bluza');
    // Zdjęcia i maski są, a po starej rzeczy nie zostały pliki.
    expect(fresh.files, old.files);
    final photo = look.items[Slot.top]!.photoPath;
    expect(fresh.images.file(photo).readAsStringSync(), 'Bluza');
  });

  test('przywrócenie na tym samym telefonie cofa późniejsze zmiany', () async {
    final before = old.files;
    final zip = await old.backup.create();
    await old.add('Dodana później');
    final opened = await old.backup.open(zip.path);
    await old.backup.restore(opened);
    expect((await old.items.watchAll().first).single.name, 'Bluza');
    expect(old.files, before);
  });

  test('brak pliku zdjęcia nie blokuje kopii', () async {
    final item = (await old.items.watchAll().first).single;
    await old.images.delete(item.photoPath);
    final zip = await old.backup.create();
    expect((await fresh.backup.open(zip.path)).itemCount, 2);
  });

  test('odrzuca pliki, które nie są dobrą kopią', () async {
    await fresh.add('Moja');
    final zip = await old.backup.create();
    final good = await unzip(zip);
    final bytes = await zip.readAsBytes();
    final manifest =
        jsonDecode(utf8.decode(good['szafa.json']!)) as Map<String, Object?>;
    List<int> changed(Map<String, Object?> change) =>
        utf8.encode(jsonEncode({...manifest, ...change}));

    final text = await File('${root.path}/a.zip').writeAsString('to nie zip');
    await expectLater(
      fresh.backup.open(text.path),
      fails(BackupProblem.notBackup),
    );
    final other = await save({
      'inne.txt': [1],
    });
    await expectLater(
      fresh.backup.open(other.path),
      fails(BackupProblem.notBackup),
    );
    final cut = await File('${root.path}/b.zip')
        .writeAsBytes(bytes.sublist(0, bytes.length ~/ 2));
    await expectLater(
      fresh.backup.open(cut.path),
      fails(BackupProblem.notBackup),
    );
    final newer = await save({
      ...good,
      'szafa.json': changed({'schema': 99}),
    });
    await expectLater(
      fresh.backup.open(newer.path),
      fails(BackupProblem.newer),
    );
    final photo = good.keys.firstWhere((name) => name.endsWith('.jpg'));
    final missing = await save({...good}..remove(photo));
    await expectLater(
      fresh.backup.open(missing.path),
      fails(BackupProblem.damaged),
    );
    final broken = await save({
      ...good,
      'szafa.sqlite': utf8.encode('zepsuta baza'),
    });
    await expectLater(
      fresh.backup.open(broken.path),
      fails(BackupProblem.damaged),
    );
    final escaping = await save({
      ...good,
      'poses/../../zly.jpg': [1],
      'szafa.json': changed({
        'files': ['poses/../../zly.jpg'],
      }),
    });
    await expectLater(
      fresh.backup.open(escaping.path),
      fails(BackupProblem.damaged),
    );
    // Podmieniony bajt w zdjęciu zapisanym bez kompresji.
    final at = latin1.decode(bytes).indexOf('Kurtka');
    final flipped = Uint8List.fromList(bytes)..[at] ^= 1;
    final corrupt = await File('${root.path}/c.zip').writeAsBytes(flipped);
    await expectLater(
      fresh.backup.open(corrupt.path),
      fails(BackupProblem.damaged),
    );

    expect((await fresh.items.watchAll().first).single.name, 'Moja');
  });
}
