import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/item_tags.dart';
import 'package:szafa/features/builder/body_stack.dart';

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
}
