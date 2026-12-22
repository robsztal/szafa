import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import '../../domain/body.dart';
import '../../domain/pose.dart';
import '../../domain/tags.dart';
import 'enum_set_converter.dart';

part 'database.g.dart';

class Items extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  TextColumn get slots => text().map(const EnumSetConverter(Slot.values))();

  /// Podkategoria, np. t-shirt, jeansy, sukienka.
  TextColumn get type => text().nullable()();
  TextColumn get styles => text().map(const EnumSetConverter(Style.values))();
  TextColumn get seasons => text().map(const EnumSetConverter(Season.values))();
  TextColumn get colors =>
      text().map(const EnumSetConverter(ItemColor.values))();

  /// ARGB z automatycznej sugestii koloru.
  IntColumn get dominantColor => integer().nullable()();

  /// Ścieżki zdjęć są względne: iOS zmienia katalog aplikacji po aktualizacji.
  TextColumn get photoPath => text()();
  TextColumn get cutoutPath => text().nullable()();

  /// Pasek zdjęcia sylwetki zajęty przez rzecz (ułamki wysokości kadru).
  /// Null: zwykłe zdjęcie, którego nie da się założyć na sylwetkę.
  RealColumn get cropTop => real().nullable()();
  RealColumn get cropBottom => real().nullable()();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();

  /// Rzeczy archiwizujemy zamiast kasować.
  BoolColumn get archived => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

class Outfits extends Table {
  TextColumn get id => text()();
  TextColumn get name => text().nullable()();
  TextColumn get photoPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Która rzecz zajmuje który slot w danym looku.
class OutfitItems extends Table {
  TextColumn get outfitId =>
      text().references(Outfits, #id, onDelete: KeyAction.cascade)();
  TextColumn get itemId => text().references(Items, #id)();
  TextColumn get slot => textEnum<Slot>()();

  @override
  Set<Column> get primaryKey => {outfitId, slot};
}

/// Zdjęcie bazowe z liniami podziału. Obowiązuje najnowsze.
class PoseTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get photoPath => text()();
  RealColumn get neck => real()();
  RealColumn get waist => real()();
  RealColumn get ankles => real()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Wynik analizy zdjęcia sylwetki i jego położenie względem bazowego.
class PosePhotos extends Table {
  /// Ścieżka zdjęcia, taka jak w rzeczach i zdjęciach bazowych.
  TextColumn get path => text()();

  /// False: analiza jeszcze się nie udała, trzeba ją powtórzyć.
  BoolColumn get analyzed => boolean()();
  TextColumn get maskPath => text().nullable()();

  /// Punkty ciała, zob. `encodeJoints`.
  TextColumn get joints => text().withDefault(const Constant('{}'))();

  /// Ręczna poprawka nakładana po dopasowaniu automatycznym.
  RealColumn get scale => real().withDefault(const Constant(1))();
  RealColumn get dx => real().withDefault(const Constant(0))();
  RealColumn get dy => real().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {path};
}

@DriftDatabase(tables: [Items, Outfits, OutfitItems, PoseTemplates, PosePhotos])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.file(File file) : super(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(items, items.cropTop);
        await m.addColumn(items, items.cropBottom);
        await m.createTable(poseTemplates);
      }
      if (from < 3) await m.createTable(posePhotos);
    },
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}

extension PoseTemplateLines on PoseTemplate {
  BodyLines get lines => BodyLines(neck: neck, waist: waist, ankles: ankles);
}

extension PosePhotoGeometry on PosePhoto {
  Joints get pose => decodeJoints(joints);

  Placement get adjustment => Placement(scale: scale, dx: dx, dy: dy);
}
