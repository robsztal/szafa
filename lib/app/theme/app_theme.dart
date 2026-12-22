import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static final light = _build(Brightness.light, AppColors.light);
  static final dark = _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.accent,
          brightness: brightness,
        ).copyWith(
          primary: colors.accent,
          onPrimary: colors.onAccent,
          surface: colors.background,
          // Tło okien z pytaniami; domyślne jest podbarwione akcentem.
          surfaceContainerHigh: colors.surface,
          onSurface: colors.ink,
          onSurfaceVariant: colors.muted,
          outline: colors.line,
          outlineVariant: colors.line,
        );

    return ThemeData(
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      fontFamily: AppTypography.sans,
      extensions: [colors],
    );
  }
}
