import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/app/app.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/data/providers.dart';
import 'package:szafa/data/repositories/items_repository.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/features/capture/photo_source.dart';

/// Szafa w pamięci; pierwsze [failures] zapisów rzeczy kończy się błędem.
class FakeItemsRepository implements ItemsRepository {
  FakeItemsRepository({this.failures = 0, bool withTemplate = false}) {
    if (withTemplate) _setTemplate('baza.jpg', BodyLines.initial);
  }

  int failures;
  PoseTemplate? template;
  final items = <Item>[];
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
  Stream<List<Item>> watchAll() async* {
    yield List.of(items);
    yield* _changes.stream.map((_) => List.of(items));
  }

  @override
  Stream<PoseTemplate?> watchTemplate() async* {
    yield template;
    yield* _changes.stream.map((_) => template);
  }

  @override
  Future<void> saveTemplate(String photoPath, BodyLines lines) async {
    _setTemplate(photoPath, lines);
    _changes.add(null);
  }

  @override
  Future<void> addFromPose(
    String photoPath,
    BodyLines lines,
    Set<Piece> pieces,
  ) async {
    if (failures > 0) {
      failures--;
      throw const FileSystemException('brak miejsca');
    }
    for (final piece in pieces) {
      items.insert(
        0,
        Item(
          id: '${items.length}',
          slots: piece.slots,
          styles: const {},
          seasons: const {},
          colors: const {},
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

class FakePhotoSource implements PhotoSource {
  @override
  Future<String?> pickPose() async => 'sylwetka.jpg';
}

Future<void> pumpApp(
  WidgetTester tester, {
  FakeItemsRepository? repository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        documentsDirectoryProvider.overrideWithValue(Directory('brak')),
        itemsRepositoryProvider.overrideWithValue(
          repository ?? FakeItemsRepository(),
        ),
        // W testach nie ma aparatu, jak na symulatorze: działa galeria.
        availableCamerasProvider.overrideWithValue(() async => []),
        photoSourceProvider.overrideWithValue(FakePhotoSource()),
      ],
      child: const SzafaApp(),
    ),
  );
  await tester.pumpAndSettle();
}
