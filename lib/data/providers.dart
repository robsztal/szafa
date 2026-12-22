import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import 'db/database.dart';
import 'images.dart';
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
  ),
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
