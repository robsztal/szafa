import 'dart:io';
import 'dart:ui';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

/// Systemowe okna do wysłania i wskazania pliku kopii.
class BackupFiles {
  const BackupFiles();

  /// False oznacza, że użytkownik zamknął okno bez wybrania celu.
  Future<bool> share(File backup, Rect origin) async {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(backup.path, mimeType: 'application/zip')],
        sharePositionOrigin: origin,
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }

  /// Null oznacza anulowanie.
  Future<String?> pick() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'ZIP',
          extensions: ['zip'],
          mimeTypes: ['application/zip'],
          uniformTypeIdentifiers: ['public.zip-archive'],
        ),
      ],
    );
    return file?.path;
  }

  /// System daje aplikacji własną kopię wybranego pliku; oryginał zostaje.
  Future<void> discardPicked(String path) async {
    final temporary = await Directory.systemTemp.resolveSymbolicLinks();
    final file = File(path);
    if (!await file.exists()) return;
    if (p.isWithin(temporary, await file.resolveSymbolicLinks())) {
      await file.delete();
    }
  }
}

final backupFilesProvider = Provider<BackupFiles>((ref) => const BackupFiles());
