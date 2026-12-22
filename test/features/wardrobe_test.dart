import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/item_tags.dart';
import 'package:szafa/domain/tags.dart';
import 'package:szafa/features/wardrobe/item_screen.dart';
import 'package:szafa/shared/widgets/pose_layer.dart';
import 'package:szafa/shared/widgets/pose_strip.dart';

import '../fakes.dart';

void main() {
  late FakeItemsRepository repository;

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  // Od najnowszej: buty (id 2), dół (id 1), góra (id 0).
  Future<void> openWardrobe(WidgetTester tester) async {
    repository = FakeItemsRepository(withTemplate: true);
    await repository.addFromPose('a.jpg', BodyLines.initial, {
      Piece.top: const ItemTags(
        colors: {ItemColor.red},
        seasons: {Season.summer},
      ),
      Piece.bottom: const ItemTags(
        colors: {ItemColor.black},
        seasons: {Season.summer},
      ),
      Piece.feet: const ItemTags(colors: {ItemColor.black}),
    });
    await pumpApp(tester, repository: repository);
    await tap(tester, find.text('SZAFA'));
  }

  testWidgets('filtry części i tagów łączą się', (tester) async {
    await openWardrobe(tester);
    expect(find.text('3 RZECZY'), findsOneWidget);

    await tap(tester, find.byTooltip('Filtry'));
    await tap(tester, find.byTooltip('Czarny'));
    await tap(tester, find.text('Gotowe'));
    expect(find.text('2 Z 3 RZECZY'), findsOneWidget);

    await tap(tester, find.text('BUTY'));
    expect(find.text('1 Z 3 RZECZY'), findsOneWidget);

    await tap(tester, find.text('GÓRA'));
    expect(find.textContaining('Nic nie pasuje'), findsOneWidget);
    await tap(tester, find.text('Pokaż wszystko'));
    expect(find.text('3 RZECZY'), findsOneWidget);
  });

  testWidgets('edycja zapisuje linie, nazwę i tagi', (tester) async {
    await openWardrobe(tester);
    await tap(tester, find.byType(ItemPhoto).last);
    await tester.drag(find.text('DO'), const Offset(0, 30));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Bluza');
    await tester.pumpAndSettle();
    await tap(tester, find.text('SPORTOWY'));
    await tap(tester, find.text('Zapisz zmiany'));

    final item = repository.items.last;
    expect(find.byType(ItemScreen), findsNothing);
    expect(item.name, 'Bluza');
    expect(item.styles, {Style.sport});
    expect(item.colors, {ItemColor.red});
    expect(item.cropBottom, greaterThan(BodyLines.initial.waist));
    expect(item.cropTop, BodyLines.initial.neck);
  });

  testWidgets('zamknięcie z niezapisanymi zmianami pyta o zgodę', (
    tester,
  ) async {
    await openWardrobe(tester);
    await tap(tester, find.byType(ItemPhoto).last);
    await tester.ensureVisible(find.byType(TextField));
    await tester.pumpAndSettle();
    await tap(tester, find.text('SPORTOWY'));

    await tap(tester, find.byType(CloseButton));
    await tap(tester, find.text('Edytuj dalej'));
    expect(find.byType(ItemScreen), findsOneWidget);

    await tap(tester, find.byType(CloseButton));
    await tap(tester, find.text('Odrzuć'));
    expect(find.byType(ItemScreen), findsNothing);
    expect(repository.items.last.styles, isEmpty);
  });

  testWidgets('archiwizacja, cofnięcie i przywrócenie z archiwum', (
    tester,
  ) async {
    await openWardrobe(tester);
    expect(find.byTooltip('Archiwum'), findsNothing);

    await tap(tester, find.byType(ItemPhoto).first);
    await tap(tester, find.byTooltip('Przenieś do archiwum'));
    expect(find.text('2 RZECZY'), findsOneWidget);
    await tap(tester, find.text('Cofnij'));
    expect(find.text('3 RZECZY'), findsOneWidget);

    await tap(tester, find.byType(ItemPhoto).first);
    await tap(tester, find.byTooltip('Przenieś do archiwum'));
    await tap(tester, find.byTooltip('Archiwum'));
    expect(find.text('1 RZECZ'), findsOneWidget);
    await tap(tester, find.byType(ItemPhoto).first);
    await tap(tester, find.byTooltip('Przywróć do szafy'));
    expect(find.text('3 RZECZY'), findsOneWidget);
  });

  testWidgets('mieści się na małym ekranie z dużym tekstem', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await openWardrobe(tester);
    await tap(tester, find.byTooltip('Filtry'));
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('Gotowe'));
    await tap(tester, find.byType(ItemPhoto).first);
    expect(find.byType(ItemScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ręczne dopasowanie przesuwa zdjęcie i da się cofnąć', (
    tester,
  ) async {
    await openWardrobe(tester);
    await tap(tester, find.byType(ItemPhoto).last);
    await tap(tester, find.byTooltip('Dopasuj do sylwetki'));

    final frame = find.byType(PlacedPose);
    final size = tester.getSize(find.bySemanticsLabel('Zdjęcie bazowe').first);
    await tester.timedDrag(
      frame,
      const Offset(60, 0),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Zapisz dopasowanie'));
    final photo = repository.photos['a.jpg']!;
    expect(photo.dx, greaterThan(0));
    expect(photo.dx, lessThanOrEqualTo(60 / size.width + 1e-9));
    expect(photo.scale, 1);

    await tap(tester, find.byTooltip('Dopasuj do sylwetki'));
    await tap(tester, find.byTooltip('Dopasowanie automatyczne'));
    await tap(tester, find.text('Zapisz dopasowanie'));
    expect(repository.photos['a.jpg']!.dx, 0);
  });
}
