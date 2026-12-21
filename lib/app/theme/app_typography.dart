import 'package:material_ui/material_ui.dart';

/// Inter do treści i nagłówków, JetBrains Mono do etykiet, tagów i liczników.
abstract final class AppTypography {
  static const sans = 'Inter';
  static const mono = 'JetBrainsMono';

  static const title = TextStyle(
    fontFamily: sans,
    fontSize: 36,
    height: 1.1,
    letterSpacing: -1,
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation.weight(700)],
  );

  static const body = TextStyle(
    fontFamily: sans,
    fontSize: 16,
    height: 1.45,
    letterSpacing: 0,
    fontWeight: FontWeight.w400,
    fontVariations: [FontVariation.weight(400)],
  );

  /// Etykieta "maszynowa"; tekst podajemy wersalikami.
  static const label = TextStyle(
    fontFamily: mono,
    fontSize: 11,
    height: 1.2,
    letterSpacing: 0.8,
    fontWeight: FontWeight.w500,
    fontVariations: [FontVariation.weight(500)],
  );
}
