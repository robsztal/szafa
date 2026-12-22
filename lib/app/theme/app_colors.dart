import 'package:material_ui/material_ui.dart';

/// Tokeny kolorów. Jedyne miejsce, w którym definiujemy barwy interfejsu.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.background,
    required this.surface,
    required this.backdrop,
    required this.ink,
    required this.muted,
    required this.line,
    required this.accent,
    required this.onAccent,
  });

  final Color background;

  /// Tło kart i pól na zdjęcia.
  final Color surface;

  /// Gładkie tło za wyciętą sylwetką.
  final Color backdrop;
  final Color ink;
  final Color muted;
  final Color line;

  /// Tylko dla stanów aktywnych, przycisku aparatu i kłódki.
  final Color accent;
  final Color onAccent;

  static const _accent = Color(0xFFFF5B1F);

  static const light = AppColors(
    background: Color(0xFFFAFAFA),
    surface: Color(0xFFFFFFFF),
    backdrop: Color(0xFFE9E8E5),
    ink: Color(0xFF0A0A0A),
    muted: Color(0xFF6B6B6B),
    line: Color(0xFFE4E4E4),
    accent: _accent,
    onAccent: Color(0xFF0A0A0A),
  );

  static const dark = AppColors(
    background: Color(0xFF0A0A0A),
    surface: Color(0xFF161616),
    backdrop: Color(0xFF2A2A2C),
    ink: Color(0xFFFAFAFA),
    muted: Color(0xFF9A9A9A),
    line: Color(0xFF262626),
    accent: _accent,
    onAccent: Color(0xFF0A0A0A),
  );

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith({
    Color? background,
    Color? surface,
    Color? backdrop,
    Color? ink,
    Color? muted,
    Color? line,
    Color? accent,
    Color? onAccent,
  }) => AppColors(
    background: background ?? this.background,
    surface: surface ?? this.surface,
    backdrop: backdrop ?? this.backdrop,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    accent: accent ?? this.accent,
    onAccent: onAccent ?? this.onAccent,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      backdrop: Color.lerp(backdrop, other.backdrop, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}
