import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:szafa/data/db/database.dart';
import 'package:szafa/data/repositories/outfits_repository.dart';
import 'package:szafa/domain/tags.dart';

void main() {
  late AppDatabase db;
  late OutfitsRepository repository;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repository = OutfitsRepository(db);
    for (final (id, slot) in [
      ('bluza', Slot.top),
      ('koszula', Slot.top),
      ('spodnie', Slot.bottom),
    ]) {
      await db
          .into(db.items)
          .insert(
            ItemsCompanion.insert(
              id: id,
              slots: {slot},
              styles: const {},
              seasons: const {},
              colors: const {},
              photoPath: '$id.jpg',
              createdAt: DateTime(2026),
            ),
          );
    }
  });

  tearDown(() => db.close());

  Map<Slot, String> ids(Look look) =>
      look.items.map((slot, item) => MapEntry(slot, item.id));

  test('looki są od najnowszego, z rzeczami w swoich sekcjach', () async {
    await repository.save(name: ' Praca ', items: {Slot.top: 'koszula'});
    await repository.save(
      name: ' ',
      items: {Slot.top: 'bluza', Slot.bottom: 'spodnie'},
    );

    final looks = await repository.watchAll().first;
    expect(looks.map((l) => l.outfit.name), [null, 'Praca']);
    expect(ids(looks.first), {Slot.top: 'bluza', Slot.bottom: 'spodnie'});
  });

  test('zmiana looku podmienia rzeczy i nie tworzy nowego', () async {
    await repository.save(
      name: 'Praca',
      items: {Slot.top: 'koszula', Slot.bottom: 'spodnie'},
    );
    final id = (await repository.watchAll().first).single.outfit.id;

    await repository.save(id: id, name: 'Dom', items: {Slot.top: 'bluza'});
    final look = (await repository.watchAll().first).single;
    expect(look.outfit.name, 'Dom');
    expect(ids(look), {Slot.top: 'bluza'});
  });

  test('usunięcie looku zostawia rzeczy w szafie', () async {
    await repository.save(items: {Slot.top: 'koszula'});
    final id = (await repository.watchAll().first).single.outfit.id;

    await repository.delete(id);
    expect(await repository.watchAll().first, isEmpty);
    expect(await db.select(db.outfitItems).get(), isEmpty);
    expect(await db.select(db.items).get(), hasLength(3));
  });
}
