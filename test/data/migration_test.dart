import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/domain/tags.dart';

// Schemat wersji 1, dokładnie taki, jaki utworzyła aplikacja z Etapu 1.
const _v1 = '''
CREATE TABLE "items" ("id" TEXT NOT NULL, "name" TEXT NULL, "slots" TEXT NOT NULL, "type" TEXT NULL, "styles" TEXT NOT NULL, "seasons" TEXT NOT NULL, "colors" TEXT NOT NULL, "dominant_color" INTEGER NULL, "photo_path" TEXT NOT NULL, "cutout_path" TEXT NULL, "favorite" INTEGER NOT NULL DEFAULT 0 CHECK ("favorite" IN (0, 1)), "archived" INTEGER NOT NULL DEFAULT 0 CHECK ("archived" IN (0, 1)), "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "outfits" ("id" TEXT NOT NULL, "name" TEXT NULL, "photo_path" TEXT NULL, "created_at" INTEGER NOT NULL, PRIMARY KEY ("id"));
CREATE TABLE "outfit_items" ("outfit_id" TEXT NOT NULL REFERENCES outfits (id) ON DELETE CASCADE, "item_id" TEXT NOT NULL REFERENCES items (id), "slot" TEXT NOT NULL, PRIMARY KEY ("outfit_id", "slot"));
INSERT INTO items (id, name, slots, styles, seasons, colors, photo_path, created_at) VALUES ('a', 'Bluza', 'top', 'casual', 'winter', 'grey', 'items/a.jpg', 1);
PRAGMA user_version = 1;
''';

void main() {
  test('migracja z wersji 1 zachowuje rzeczy', () async {
    final db = AppDatabase(
      NativeDatabase.memory(setup: (raw) => raw.execute(_v1)),
    );
    addTearDown(db.close);

    final item = await db.select(db.items).getSingle();
    expect(item.name, 'Bluza');
    expect(item.slots, {Slot.top});
    expect(item.cropTop, isNull);
    expect(await db.select(db.poseTemplates).get(), isEmpty);
    expect(await db.select(db.posePhotos).get(), isEmpty);
  });
}
