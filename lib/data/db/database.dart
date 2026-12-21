import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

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

@DriftDatabase(tables: [Items, Outfits, OutfitItems])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  AppDatabase.file(File file) : super(NativeDatabase.createInBackground(file));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) => customStatement('PRAGMA foreign_keys = ON'),
  );
}
