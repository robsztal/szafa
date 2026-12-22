import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/features/backup/backup_files.dart';

void main() {
  test('usuwa tylko tymczasową kopię wybranego pliku', () async {
    final temporary = await Directory.systemTemp.createTemp('szafa_test');
    final project = await Directory('build').create();
    final outside = await project.createTemp('szafa_test');
    addTearDown(() => temporary.delete(recursive: true));
    addTearDown(() => outside.delete(recursive: true));
    final copy = await File('${temporary.path}/a.zip').writeAsString('a');
    final original = await File('${outside.path}/a.zip').writeAsString('a');

    await const BackupFiles().discardPicked(copy.path);
    await const BackupFiles().discardPicked(original.path);
    await const BackupFiles().discardPicked('${temporary.path}/brak.zip');
    expect(copy.existsSync(), isFalse);
    expect(original.existsSync(), isTrue);
  });
}
