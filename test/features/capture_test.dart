import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/domain/tags.dart';
import 'package:szafa/features/capture/item_form_sheet.dart';

import '../fakes.dart';

// W testach nie ma aparatu, więc ekran działa jak na symulatorze: z galerią.
void main() {
  Future<void> openForm(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Dodaj ubranie'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Wybierz z galerii'));
    await tester.pumpAndSettle();
  }

  Future<void> tapChip(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label));
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('galeria → tagi → rzecz w szafie', (tester) async {
    final repository = FakeItemsRepository();
    await pumpApp(tester, repository: repository);
    await openForm(tester);

    // Bez części garderoby nie da się zapisać.
    await tester.tap(find.text('Wybierz część garderoby'));
    await tester.pumpAndSettle();
    expect(repository.drafts, isEmpty);

    await tapChip(tester, '04 GÓRA');
    await tapChip(tester, '05 DÓŁ');
    await tapChip(tester, 'SPORTOWY');
    await tapChip(tester, 'SPORTOWY'); // drugie dotknięcie odznacza
    await tapChip(tester, 'LATO');
    await tapChip(tester, 'CZERWONY');
    await tester.tap(find.text('Dodaj do szafy'));
    await tester.pumpAndSettle();

    final draft = repository.drafts.single;
    expect(draft.slots, {Slot.top, Slot.bottom});
    expect(draft.styles, isEmpty);
    expect(draft.seasons, {Season.summer});
    expect(draft.colors, {ItemColor.red});

    // Zostajemy w aparacie, żeby dodać kolejną rzecz.
    expect(find.text('DODANO: 1'), findsOneWidget);
    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SZAFA'));
    await tester.pumpAndSettle();
    expect(find.text('1 RZECZ'), findsOneWidget);
  });

  testWidgets('błąd zapisu zachowuje tagi i pozwala ponowić', (tester) async {
    final repository = FakeItemsRepository(failures: 1);
    await pumpApp(tester, repository: repository);
    await openForm(tester);
    await tapChip(tester, '06 BUTY');

    await tester.tap(find.text('Dodaj do szafy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nie udało się zapisać'), findsOneWidget);

    await tester.tap(find.text('Dodaj do szafy'));
    await tester.pumpAndSettle();
    expect(repository.drafts.single.slots, {Slot.feet});
  });

  testWidgets('anulowanie przycięcia nie otwiera formularza', (tester) async {
    await pumpApp(tester, photos: FakePhotoSource(cropResult: null));
    await openForm(tester);
    expect(find.byType(ItemFormSheet), findsNothing);
  });

  testWidgets('formularz mieści się na małym ekranie z dużym tekstem', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester);
    await openForm(tester);
    expect(find.byType(ItemFormSheet), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
