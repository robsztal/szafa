import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/app/app.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/data/providers.dart';
import 'package:szafa/data/repositories/items_repository.dart';
import 'package:szafa/domain/item_draft.dart';
import 'package:szafa/features/capture/photo_source.dart';

/// Szafa w pamięci; pierwsze [failures] zapisów kończy się błędem.
class FakeItemsRepository implements ItemsRepository {
  FakeItemsRepository({this.failures = 0});

  int failures;
  final drafts = <ItemDraft>[];
  final _items = <Item>[];
  final _changes = StreamController<List<Item>>.broadcast();

  @override
  Stream<List<Item>> watchAll() async* {
    yield List.of(_items);
    yield* _changes.stream;
  }

  @override
  Future<void> add(ItemDraft draft, {required String photoPath}) async {
    if (failures > 0) {
      failures--;
      throw const FileSystemException('brak miejsca');
    }
    drafts.add(draft);
    _items.insert(
      0,
      Item(
        id: '${_items.length}',
        name: draft.name,
        slots: draft.slots,
        styles: draft.styles,
        seasons: draft.seasons,
        colors: draft.colors,
        photoPath: photoPath,
        favorite: false,
        archived: false,
        createdAt: DateTime(2026),
      ),
    );
    _changes.add(List.of(_items));
  }
}

class FakePhotoSource implements PhotoSource {
  FakePhotoSource({this.cropResult = 'przyciete.jpg'});

  final String? cropResult;

  @override
  Future<String?> pickFromGallery() async => 'oryginal.jpg';

  @override
  Future<String?> crop(String path) async => cropResult;
}

Future<void> pumpApp(
  WidgetTester tester, {
  FakeItemsRepository? repository,
  FakePhotoSource? photos,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentsDirectoryProvider.overrideWithValue(Directory('brak')),
        itemsRepositoryProvider.overrideWithValue(
          repository ?? FakeItemsRepository(),
        ),
        availableCamerasProvider.overrideWithValue(() async => []),
        photoSourceProvider.overrideWithValue(photos ?? FakePhotoSource()),
      ],
      child: const SzafaApp(),
    ),
  );
  await tester.pumpAndSettle();
}
