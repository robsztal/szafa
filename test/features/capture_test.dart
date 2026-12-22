import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/data/pose_analyzer.dart';
import 'package:szafa/domain/body.dart';
import 'package:szafa/domain/pose.dart';
import 'package:szafa/domain/tags.dart';
import 'package:szafa/features/capture/lines_screen.dart';
import 'package:szafa/features/capture/mirror_screen.dart';

import '../fakes.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openLines(WidgetTester tester) async {
    await tap(tester, find.byTooltip('Dodaj ubranie'));
    await tap(tester, find.byTooltip('Wybierz z galerii'));
    expect(find.byType(LinesScreen), findsOneWidget);
  }

  testWidgets('pierwsze zdjęcie staje się bazą z przesuniętą linią', (
    tester,
  ) async {
    final repository = FakeItemsRepository();
    await pumpApp(tester, repository: repository);
    await openLines(tester);

    await tester.drag(find.text('PAS'), const Offset(0, 40));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Ustaw jako bazę'));

    expect(repository.template!.waist, greaterThan(BodyLines.initial.waist));
    expect(repository.template!.neck, BodyLines.initial.neck);
    expect(repository.items, isEmpty);
    // Od razu można robić zdjęcia ubrań.
    expect(find.text('STAŃ JAK NA NAKŁADCE'), findsOneWidget);
  });

  testWidgets('z jednego zdjęcia zapisuje wybrane części', (tester) async {
    final repository = FakeItemsRepository(withTemplate: true);
    await pumpApp(tester, repository: repository);
    await openLines(tester);

    await tap(tester, find.text('Wybierz, co zapisać'));
    expect(repository.items, isEmpty);

    // Sukienka wyklucza osobną górę i odwrotnie.
    await tap(tester, find.text('SUKIENKA / KOMBINEZON'));
    await tap(tester, find.text('GÓRA'));
    await tap(tester, find.text('BUTY'));
    await tap(tester, find.text('Dalej'));

    // Kolor jest osobny dla każdej rzeczy, a styl i pora roku wspólne.
    await tap(tester, find.byTooltip('Czerwony').first);
    await tap(tester, find.byTooltip('Czarny').last);
    await tap(tester, find.text('ZIMA'));
    await tap(tester, find.text('Dodaj do szafy'));

    expect(repository.items.map((i) => i.slots), [
      {Slot.feet},
      {Slot.top},
    ]);
    expect(repository.items.map((i) => i.colors), [
      {ItemColor.black},
      {ItemColor.red},
    ]);
    expect(repository.items.every((i) => i.seasons.length == 1), isTrue);
    expect(find.text('DODANO: 2'), findsOneWidget);
  });

  testWidgets('po błędzie zapisu można ponowić', (tester) async {
    final repository = FakeItemsRepository(withTemplate: true, failures: 1);
    await pumpApp(tester, repository: repository);
    await openLines(tester);
    await tap(tester, find.text('DÓŁ'));
    await tap(tester, find.text('Dalej'));

    await tap(tester, find.text('Dodaj do szafy'));
    expect(find.textContaining('Nie udało się zapisać'), findsOneWidget);
    await tap(tester, find.text('Dodaj do szafy'));
    expect(repository.items, hasLength(1));
  });

  testWidgets('nowe zdjęcie bazowe z kreatora zastępuje stare', (tester) async {
    final repository = FakeItemsRepository(withTemplate: true);
    await pumpApp(tester, repository: repository);
    await tap(tester, find.byTooltip('Nowe zdjęcie bazowe'));
    expect(find.text('ZDJĘCIE BAZOWE'), findsOneWidget);
    await tap(tester, find.byTooltip('Wybierz z galerii'));
    await tap(tester, find.text('Ustaw jako bazę'));
    expect(repository.template!.photoPath, 'sylwetka.jpg');
  });

  testWidgets('mieści się na małym ekranie z dużym tekstem', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester, repository: FakeItemsRepository(withTemplate: true));
    await openLines(tester);
    expect(tester.takeException(), isNull);
    await tap(tester, find.text('GÓRA'));
    await tap(tester, find.text('Dalej'));
    expect(tester.takeException(), isNull);
  });

  test('linie nie mogą się minąć', () {
    const lines = BodyLines.initial;
    expect(lines.moveNeck(0.9).neck, lessThan(lines.waist));
    expect(lines.moveWaist(0).waist, greaterThan(lines.neck));
    expect(lines.moveAnkles(2).ankles, lessThan(1));
  });

  testWidgets('linie trafiają w te same miejsca ciała co na bazie', (
    tester,
  ) async {
    const base = {
      Joint.maskTop: Point(0.5, 0.1),
      Joint.maskBottom: Point(0.5, 0.9),
    };
    // Ta sama osoba stoi o 0,05 kadru niżej.
    const lower = {
      Joint.maskTop: Point(0.5, 0.15),
      Joint.maskBottom: Point(0.5, 0.95),
    };
    final repository = FakeItemsRepository(withTemplate: true)
      ..setPose('baza.jpg', base);
    await pumpApp(
      tester,
      repository: repository,
      analyzer: FakePoseAnalyzer()..result = const PoseAnalysis(joints: lower),
    );
    await openLines(tester);
    await tap(tester, find.text('GÓRA'));
    await tap(tester, find.text('Dalej'));
    await tap(tester, find.text('Dodaj do szafy'));

    final item = repository.items.single;
    expect(item.cropTop, closeTo(BodyLines.initial.neck + 0.05, 1e-9));
    expect(item.cropBottom, closeTo(BodyLines.initial.waist + 0.05, 1e-9));
  });

  testWidgets('kolor podpowiada się ze zdjęcia i daje się zmienić', (
    tester,
  ) async {
    final repository = FakeItemsRepository(withTemplate: true);
    final colors = FakeColorSuggester()
      ..result = {
        Piece.top: {ItemColor.red},
        Piece.feet: {ItemColor.black},
      };
    await pumpApp(tester, repository: repository, colors: colors);
    await openLines(tester);
    await tap(tester, find.text('GÓRA'));
    await tap(tester, find.text('BUTY'));
    await tap(tester, find.text('Dalej'));

    expect(find.textContaining('podpowiedziane'), findsOneWidget);
    await tap(tester, find.byTooltip('Czerwony').first);
    await tap(tester, find.byTooltip('Zielony').first);
    await tap(tester, find.text('Dodaj do szafy'));
    expect(repository.items.map((i) => i.colors), [
      {ItemColor.black},
      {ItemColor.green},
    ]);
  });

  testWidgets('zdjęcie z lustra ma podgląd i wybór wersji', (tester) async {
    final repository = FakeItemsRepository(withTemplate: true);
    await pumpApp(tester, repository: repository);

    Future<void> add({required bool reflect}) async {
      await tap(tester, find.byTooltip('Wybierz z galerii'));
      expect(find.byType(MirrorScreen), findsOneWidget);
      if (!reflect) await tap(tester, find.text('Odbij rękę'));
      await tap(tester, find.text('Dalej'));
      await tap(tester, find.text('GÓRA'));
      await tap(tester, find.text('Dalej'));
      await tap(tester, find.text('Dodaj do szafy'));
    }

    await tap(tester, find.byTooltip('Dodaj ubranie'));
    await tap(tester, find.text('LUSTRO'));
    await add(reflect: true);
    await add(reflect: false);
    expect(repository.items.map((i) => i.photoPath), [
      'odwrocone.lustro.png',
      'odbite.lustro.png',
    ]);
  });
}
