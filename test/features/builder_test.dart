import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/domain/body.dart';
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
      Piece.top,
      Piece.bottom,
    });
    await repository.addFromPose('b.jpg', BodyLines.initial, {Piece.top});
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
}
