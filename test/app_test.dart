import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:szafa/app/app.dart';
import 'package:szafa/app/theme/app_colors.dart';
import 'package:szafa/app/theme/app_typography.dart';
import 'package:szafa/features/builder/builder_screen.dart';
import 'package:szafa/features/capture/capture_screen.dart';
import 'package:szafa/features/looks/looks_screen.dart';
import 'package:szafa/features/wardrobe/wardrobe_screen.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SzafaApp()));
    await tester.pumpAndSettle();
  }

  testWidgets('fonty z motywu są w paczce aplikacji', (tester) async {
    final manifest =
        jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final families = manifest.map((font) => (font as Map)['family']);
    expect(families, containsAll([AppTypography.sans, AppTypography.mono]));
  });

  testWidgets('startuje w kreatorze i przełącza zakładki', (tester) async {
    await pumpApp(tester);
    expect(find.byType(BuilderScreen), findsOneWidget);

    await tester.tap(find.text('SZAFA'));
    await tester.pumpAndSettle();
    expect(find.byType(WardrobeScreen), findsOneWidget);
    expect(find.byType(BuilderScreen), findsNothing);

    await tester.tap(find.text('LOOKI'));
    await tester.pumpAndSettle();
    expect(find.byType(LooksScreen), findsOneWidget);
  });

  testWidgets('aparat zakrywa tab bar, a zamknięcie wraca do zakładki', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('SZAFA'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Dodaj ubranie'));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsOneWidget);
    expect(find.text('LOOKI'), findsNothing);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.byType(CaptureScreen), findsNothing);
    expect(find.byType(WardrobeScreen), findsOneWidget);
  });

  testWidgets('motyw podąża za ustawieniem systemu', (tester) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final (brightness, colors) in [
      (Brightness.light, AppColors.light),
      (Brightness.dark, AppColors.dark),
    ]) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await pumpApp(tester);
      final context = tester.element(find.byType(BuilderScreen));
      expect(AppColors.of(context).background, colors.background);
      expect(Theme.of(context).scaffoldBackgroundColor, colors.background);
    }
  });

  testWidgets('mieści się na małym ekranie z dużym tekstem', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester);
    expect(tester.takeException(), isNull);
  });
}
