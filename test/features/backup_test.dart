import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/data/backup.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/item_tags.dart';
import 'package:szafa/features/backup/backup_screen.dart';

import '../fakes.dart';

class _FakeBackup implements BackupService {
  _FakeBackup({this.problem});

  final BackupProblem? problem;
  final backup = _FakeOpened();
  bool discarded = false;
  bool restored = false;

  @override
  Future<File> create() async => File('szafa.zip');

  @override
  Future<void> discard(File backup) async => discarded = true;

  @override
  Future<OpenedBackup> open(String zipPath) async =>
      problem == null ? backup : throw BackupException(problem!);

  @override
  Future<void> restore(OpenedBackup backup) async => restored = true;
}

class _FakeOpened implements OpenedBackup {
  bool closed = false;

  @override
  DateTime get createdAt => DateTime(2026, 12, 5);
  @override
  int get itemCount => 22;
  @override
  int get lookCount => 3;
  @override
  Future<void> close() async => closed = true;
}

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<FakeItemsRepository> wardrobe() async {
    final repository = FakeItemsRepository(withTemplate: true);
    await repository.addFromPose('a.jpg', BodyLines.initial, {
      Piece.top: const ItemTags(),
    });
    return repository;
  }

  testWidgets('zapisuje kopię i sprząta po niej', (tester) async {
    final backup = _FakeBackup();
    final files = FakeBackupFiles();
    await pumpApp(
      tester,
      repository: await wardrobe(),
      backup: backup,
      backupFiles: files,
    );
    await tap(tester, find.text('SZAFA'));
    await tap(tester, find.byTooltip('Kopia zapasowa'));
    await tap(tester, find.text('Zapisz kopię'));

    expect(files.shared!.path, 'szafa.zip');
    expect(backup.discarded, isTrue);
    expect(find.text('Kopia gotowa.'), findsOneWidget);
  });

  testWidgets('przywraca dopiero po potwierdzeniu', (tester) async {
    final backup = _FakeBackup();
    await pumpApp(
      tester,
      repository: await wardrobe(),
      backup: backup,
      backupFiles: FakeBackupFiles(toPick: 'kopia.zip'),
    );
    await tap(tester, find.text('SZAFA'));
    await tap(tester, find.byTooltip('Kopia zapasowa'));

    await tap(tester, find.text('Przywróć z pliku'));
    expect(
      find.textContaining('Kopia z 5.12.2026: 22 rzeczy, 3 looki.'),
      findsOneWidget,
    );
    expect(find.textContaining('(1 rzecz, 0 looków)'), findsOneWidget);
    await tap(tester, find.text('Anuluj'));
    expect(backup.restored, isFalse);
    expect(backup.backup.closed, isTrue);

    await tap(tester, find.text('Przywróć z pliku'));
    await tap(tester, find.text('Przywróć'));
    expect(backup.restored, isTrue);
    expect(find.text('Przywrócono: 22 rzeczy, 3 looki.'), findsOneWidget);
  });

  testWidgets('na nowym telefonie prowadzi do kopii i pokazuje błąd', (
    tester,
  ) async {
    await pumpApp(
      tester,
      backup: _FakeBackup(problem: BackupProblem.damaged),
      backupFiles: FakeBackupFiles(toPick: 'kopia.zip'),
    );
    await tap(tester, find.text('Mam kopię zapasową'));
    expect(find.byType(BackupScreen), findsOneWidget);
    // Nie ma jeszcze czego zapisywać.
    final save = find.widgetWithText(FilledButton, 'Zapisz kopię');
    expect(tester.widget<FilledButton>(save).enabled, isFalse);

    await tap(tester, find.text('Przywróć z pliku'));
    expect(find.text(BackupProblem.damaged.message), findsOneWidget);
  });
}
