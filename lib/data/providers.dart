import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'backup.dart';
import 'color_suggester.dart';
import 'db/database.dart';
import 'images.dart';
import 'mirror_photo.dart';
import 'pose_analyzer.dart';
import 'repositories/items_repository.dart';
import 'repositories/outfits_repository.dart';

/// Katalog danych aplikacji; ustawiany w `main`, w testach nadpisywany.
final documentsDirectoryProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('Nadpisz w ProviderScope'),
);

final databaseProvider = Provider<AppDatabase>((ref) {
  final directory = ref.watch(documentsDirectoryProvider);
  final db = AppDatabase.file(File(p.join(directory.path, 'szafa.sqlite')));
  ref.onDispose(db.close);
  return db;
});

final imageStoreProvider = Provider<ImageStore>(
  (ref) => ImageStore(ref.watch(documentsDirectoryProvider)),
);

final itemsRepositoryProvider = Provider<ItemsRepository>(
  (ref) => ItemsRepository(
    ref.watch(databaseProvider),
    ref.watch(imageStoreProvider),
    ref.watch(poseAnalyzerProvider),
  ),
);

final poseAnalyzerProvider = Provider<PoseAnalyzer>((ref) => PoseAnalyzer());

final colorSuggesterProvider = Provider<ColorSuggester>(
  (ref) => ColorSuggester(ref.watch(poseAnalyzerProvider)),
);

final mirrorProcessorProvider = Provider<MirrorProcessor>(
  (ref) => MirrorProcessor(ref.watch(poseAnalyzerProvider)),
);

final backupProvider = Provider<BackupService>(
  (ref) =>
      BackupService(ref.watch(databaseProvider), ref.watch(imageStoreProvider)),
);

final posePhotosProvider = StreamProvider<Map<String, PosePhoto>>(
  (ref) => ref.watch(itemsRepositoryProvider).watchPhotos(),
);

/// Raz na uruchomienie uzupełnia brakujące analizy zdjęć.
final analyzeMissingProvider = FutureProvider<void>(
  (ref) => ref.watch(itemsRepositoryProvider).analyzeMissing(),
  retry: (_, _) => null,
);

/// Null, gdy pliku maski nie da się odczytać.
final poseMasksProvider = FutureProvider.autoDispose.family<PoseMasks?, String>(
  (ref, path) async {
    // Przewijanie tam i z powrotem nie powinno dekodować maski od nowa.
    final link = ref.keepAlive();
    Timer? timer;
    ref
      ..onCancel(() => timer = Timer(const Duration(seconds: 20), link.close))
      ..onResume(() => timer?.cancel());
    PoseMasks? masks;
    ref.onDispose(() {
      timer?.cancel();
      masks?.dispose();
    });
    try {
      masks = await PoseMasks.decode(
        await ref.watch(imageStoreProvider).file(path).readAsBytes(),
      );
    } on Exception {
      return null;
    }
    if (!ref.mounted) masks.dispose();
    return masks;
  },
);

final itemsProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemsRepositoryProvider).watchAll(),
);

final templateProvider = StreamProvider<PoseTemplate?>(
  (ref) => ref.watch(itemsRepositoryProvider).watchTemplate(),
);

final archivedItemsProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(itemsRepositoryProvider).watchAll(archived: true),
);

final outfitsRepositoryProvider = Provider<OutfitsRepository>(
  (ref) => OutfitsRepository(ref.watch(databaseProvider)),
);

final looksProvider = StreamProvider<List<Look>>(
  (ref) => ref.watch(outfitsRepositoryProvider).watchAll(),
);
