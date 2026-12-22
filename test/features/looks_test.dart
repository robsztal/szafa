import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/item_tags.dart';
import 'package:szafa/domain/tags.dart';
import 'package:szafa/features/builder/body_stack.dart';
import 'package:szafa/features/builder/builder_state.dart';
import 'package:szafa/features/looks/looks_screen.dart';
import 'package:szafa/shared/widgets/pose_strip.dart';
import 'package:szafa/shared/counts.dart';

import '../fakes.dart';

void main() {
  late FakeItemsRepository wardrobe;
  late FakeOutfitsRepository outfits;

  setUp(() {
    wardrobe = FakeItemsRepository(withTemplate: true);
    outfits = FakeOutfitsRepository(wardrobe);
  });

  Future<void> add(Piece piece, [ItemTags tags = const ItemTags()]) =>
      wardrobe.addFromPose('a.jpg', BodyLines.initial, {piece: tags});

  Future<void> open(WidgetTester tester) =>
      pumpApp(tester, repository: wardrobe, outfits: outfits);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    // Etykieta z kłódką oddaje dotyk warstwie przewijania.
    await tester.tap(finder, warnIfMissed: false);
    await tester.pumpAndSettle();
  }

  Future<void> swipe(WidgetTester tester, int lane) async {
    await tester.fling(
      find.byType(PageView).at(lane),
      const Offset(-200, 0),
      1000,
    );
    await tester.pumpAndSettle();
  }

  // Z lewej strony sekcji, z dala od kłódki.
  Future<void> openTiles(WidgetTester tester) async {
    final lane = tester.getRect(find.byType(PageView).first);
    await tester.tapAt(lane.centerLeft + const Offset(10, 0));
    await tester.pumpAndSettle();
  }

  Map<Slot, String> worn(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(BodyStack)))
          .read(wornProvider)
          .map((slot, item) => MapEntry(slot, item.id));

  testWidgets('zapis, otwarcie i zmiana looku', (tester) async {
    await add(Piece.top);
    await add(Piece.bottom);
    await open(tester);

    // Bez wybranej rzeczy nie ma czego zapisać.
    await tap(tester, find.text('Zapisz look'));
    expect(find.byType(TextField), findsNothing);

    await swipe(tester, 0);
    await tap(tester, find.text('Zapisz look'));
    await tester.enterText(find.byType(TextField), 'Praca');
    await tap(tester, find.text('Zapisz'));
    expect(outfits.looks.single.items.keys, {Slot.top});

    await tap(tester, find.text('LOOKI'));
    expect(find.text('1 LOOK'), findsOneWidget);
    await tap(tester, find.byType(LookTile));
    await tap(tester, find.text('Otwórz w kreatorze'));
    expect(find.text('GÓRA 1/1'), findsOneWidget);

    await swipe(tester, 1);
    await tap(tester, find.text('Zapisz look'));
    expect(find.text('Zapisz jako nowy'), findsOneWidget);
    await tap(tester, find.text('Zapisz zmiany'));
    expect(outfits.looks.single.items.keys, {Slot.top, Slot.bottom});
    expect(outfits.looks.single.outfit.name, 'Praca');
  });

  testWidgets('usunięcie looku wymaga potwierdzenia', (tester) async {
    await add(Piece.top);
    await outfits.save(items: {Slot.top: '0'});
    await open(tester);
    await tap(tester, find.text('LOOKI'));
    await tap(tester, find.byType(LookTile));

    await tap(tester, find.byTooltip('Usuń look'));
    await tap(tester, find.text('Anuluj'));
    expect(outfits.looks, hasLength(1));

    await tap(tester, find.byTooltip('Usuń look'));
    await tap(tester, find.text('Usuń'));
    expect(outfits.looks, isEmpty);
    expect(find.text('0 LOOKÓW'), findsOneWidget);
  });

  testWidgets('look z rzeczą z archiwum nadal się otwiera', (tester) async {
    await add(Piece.top);
    await outfits.save(items: {Slot.top: '0'});
    await wardrobe.setArchived('0', archived: true);
    await open(tester);
    expect(find.text('GÓRA 0/0'), findsOneWidget);

    await tap(tester, find.text('LOOKI'));
    await tap(tester, find.byType(LookTile));
    await tap(tester, find.text('Otwórz w kreatorze'));
    expect(find.text('GÓRA 1/1'), findsOneWidget);
    expect(worn(tester), {Slot.top: '0'});
  });

  testWidgets('stuknięcie sekcji pozwala wybrać z kafelków', (tester) async {
    await add(Piece.top);
    await add(Piece.top);
    await open(tester);

    await openTiles(tester);
    await tap(tester, find.byType(ItemPhoto).last);
    expect(find.text('GÓRA 2/2'), findsOneWidget);
    expect(worn(tester), {Slot.top: '0'});

    await openTiles(tester);
    await tap(tester, find.byType(PoseStrip).first);
    expect(find.text('GÓRA 0/2'), findsOneWidget);
  });

  testWidgets('losowanie omija zablokowane sekcje', (tester) async {
    for (var i = 0; i < 3; i++) {
      await add(Piece.top);
    }
    await add(Piece.bottom);
    await open(tester);

    await tap(tester, find.text('DÓŁ 0/1'));
    await tap(tester, find.text('Losuj'));
    final first = worn(tester);
    expect(first.keys, {Slot.top});

    // Kolejne losowanie zawsze coś zmienia, a ekran nadąża za wyborem.
    await tap(tester, find.text('Losuj'));
    expect(worn(tester)[Slot.top], isNot(first[Slot.top]));
    final page = wardrobe.items
        .where((i) => i.slots.contains(Slot.top))
        .toList()
        .indexWhere((i) => i.id == worn(tester)[Slot.top]);
    expect(find.text('GÓRA ${page + 1}/3'), findsOneWidget);

    await tap(tester, find.text('DÓŁ 0/1'));
    await tap(tester, find.text('Losuj'));
    expect(worn(tester).keys, {Slot.top, Slot.bottom});
  });

  testWidgets('sukienka: bez dołu w looku i bez zakrywania blokady', (
    tester,
  ) async {
    await add(Piece.onePiece);
    await add(Piece.bottom);
    await open(tester);
    await swipe(tester, 1);
    expect(worn(tester), {Slot.bottom: '1'});

    await tap(tester, find.text('DÓŁ 1/1'));
    await tap(tester, find.text('Losuj'));
    expect(worn(tester), {Slot.bottom: '1'});

    await tap(tester, find.text('DÓŁ 1/1'));
    await tap(tester, find.text('Losuj'));
    expect(worn(tester), {Slot.top: '0'});
  });

  testWidgets('filtr zawęża przewijanie, ale nie zdejmuje ubrania', (
    tester,
  ) async {
    await add(Piece.top, const ItemTags(colors: {ItemColor.red}));
    await add(Piece.top, const ItemTags(colors: {ItemColor.black}));
    await add(Piece.top);
    await open(tester);
    await swipe(tester, 0);
    expect(worn(tester), {Slot.top: '2'});

    await tap(tester, find.byTooltip('Filtry'));
    await tap(tester, find.byTooltip('Czerwony'));
    await tap(tester, find.text('Gotowe'));
    expect(find.text('GÓRA 1/2'), findsOneWidget);
    expect(worn(tester), {Slot.top: '2'});

    // Losujemy tylko z pasujących.
    await tap(tester, find.text('Losuj'));
    expect(worn(tester), {Slot.top: '0'});
    await tap(tester, find.text('Losuj'));
    expect(worn(tester), {Slot.top: '0'});
  });

  testWidgets('mieści się na małym ekranie z dużym tekstem', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await add(Piece.top);
    await outfits.save(
      name: 'Bardzo długa nazwa looku',
      items: {Slot.top: '0'},
    );
    await open(tester);
    await swipe(tester, 0);
    await tap(tester, find.text('Zapisz look'));
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('Zapisz'));
    await tap(tester, find.text('LOOKI'));
    await tap(tester, find.byType(LookTile).last);
    expect(find.text('Otwórz w kreatorze'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('odmiana liczby looków', () {
    expect([1, 3, 5, 12, 22].map(lookCount), [
      '1 look',
      '3 looki',
      '5 looków',
      '12 looków',
      '22 looki',
    ]);
  });
}
