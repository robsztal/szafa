import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/item_tags.dart';
import 'package:szafa/domain/tags.dart';
import 'package:szafa/features/builder/body_stack.dart';
import 'package:szafa/shared/widgets/pose_layer.dart';

import '../fakes.dart';

void main() {
  testWidgets('bez zdjęcia bazowego kreator mówi, od czego zacząć', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('ZACZNIJ OD SIEBIE'), findsOneWidget);
    expect(find.byType(BodyStack), findsNothing);
  });

  testWidgets('sekcje przewijają się niezależnie', (tester) async {
    final repository = FakeItemsRepository(withTemplate: true);
    await repository.addFromPose('a.jpg', BodyLines.initial, {
      Piece.top: const ItemTags(),
      Piece.bottom: const ItemTags(),
    });
    await repository.addFromPose('b.jpg', BodyLines.initial, {
      Piece.top: const ItemTags(),
    });
    await pumpApp(tester, repository: repository);

    expect(find.text('GÓRA 0/2'), findsOneWidget);
    expect(find.text('DÓŁ 0/1'), findsOneWidget);
    expect(find.text('BUTY 0/0'), findsOneWidget);

    await tester.fling(
      find.byType(PageView).first,
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('GÓRA 1/2'), findsOneWidget);
    expect(find.text('DÓŁ 0/1'), findsOneWidget);
  });

  testWidgets('wybór zostaje przy tej samej rzeczy, gdy zmienia się lista', (
    tester,
  ) async {
    final repository = FakeItemsRepository(withTemplate: true);
    const top = {Piece.top: ItemTags()};
    await repository.addFromPose('a.jpg', BodyLines.initial, top);
    await pumpApp(tester, repository: repository);
    await tester.fling(
      find.byType(PageView).first,
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();
    expect(find.text('GÓRA 1/1'), findsOneWidget);

    // Nowa rzecz wchodzi na początek, więc wybrana przesuwa się na 2.
    await repository.addFromPose('b.jpg', BodyLines.initial, top);
    await tester.pumpAndSettle();
    expect(find.text('GÓRA 2/2'), findsOneWidget);

    // Po archiwizacji wybranej wraca ubranie ze zdjęcia bazowego.
    await repository.setArchived('0', archived: true);
    await tester.pumpAndSettle();
    expect(find.text('GÓRA 0/1'), findsOneWidget);
  });

  testWidgets('nogi pod spódnicą leżą pod butami, a spodnie nad nimi', (
    tester,
  ) async {
    final repository = FakeItemsRepository(withTemplate: true);
    for (final path in ['baza.jpg', 'dol.jpg', 'buty.jpg']) {
      repository.setPose(path, const {}, maskPath: '$path.png');
    }
    const lines = BodyLines.initial;
    await repository.addFromPose('dol.jpg', lines, {
      Piece.bottom: const ItemTags(),
    });
    await repository.addFromPose('buty.jpg', lines, {
      Piece.feet: const ItemTags(),
    });
    final skirt = repository.items.last;

    Future<List<String>> layers(double hem) async {
      await tester.pumpWidget(const SizedBox());
      await repository.update(
        skirt.id,
        const ItemTags(),
        cropTop: lines.waist,
        cropBottom: hem,
      );
      final outfits = FakeOutfitsRepository(repository);
      await outfits.save(
        items: {Slot.bottom: skirt.id, Slot.feet: repository.items.first.id},
      );
      await pumpApp(tester, repository: repository, outfits: outfits);
      await tester.tap(find.text('LOOKI'));
      await tester.pumpAndSettle();
      return [
        for (final layer in tester.widgetList<PoseLayer>(
          find.descendant(
            of: find.byType(BodyPreview),
            matching: find.byType(PoseLayer),
          ),
        ))
          if (layer.photoPath != 'baza.jpg') layer.photoPath,
      ];
    }

    expect(await layers(0.65), ['dol.jpg', 'buty.jpg', 'dol.jpg']);
    expect(await layers(lines.ankles), ['buty.jpg', 'dol.jpg']);
  });
}
