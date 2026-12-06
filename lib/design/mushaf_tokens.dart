import 'package:flutter/material.dart';

/// Semantic color palette for the Mushaf Noor design system.
///
/// Provides [light] ("Mushaf Noor") and [dark] ("Mushaf Night") token sets,
/// exposed via [ThemeExtension] and accessible through `context.mushafColors`.
@immutable
class MushafColors extends ThemeExtension<MushafColors> {
  const MushafColors({
    required this.background,
    required this.surface,
    required this.card,
    required this.textPrimary,
    required this.textMuted,
    required this.gold,
    required this.onGold,
    required this.emerald,
    required this.onEmerald,
    required this.border,
    required this.error,
    required this.onError,
  });

  final Color background;
  final Color surface;
  final Color card;
  final Color textPrimary;
  final Color textMuted;
  final Color gold;
  final Color onGold;
  final Color emerald;
  final Color onEmerald;
  final Color border;
  final Color error;
  final Color onError;

  // Raw const palette values for compile-time const contexts.
  static const Color lightBackground = Color(0xFFFAF6EC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF122A21);
  static const Color lightTextMuted = Color(0xFF5C6B62);
  static const Color lightGold = Color(0xFFC9A227);
  static const Color lightOnGold = Color(0xFF122A21);
  static const Color lightEmerald = Color(0xFF1E7A5A);
  static const Color lightOnEmerald = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE7DFC8);
  static const Color lightError = Color(0xFFB3261E);
  static const Color lightOnError = Color(0xFFFFFFFF);

  static const Color darkBackground = Color(0xFF0C1B16);
  static const Color darkSurface = Color(0xFF122A21);
  static const Color darkCard = Color(0xFF14352A);
  static const Color darkTextPrimary = Color(0xFFF5EEDD);
  static const Color darkTextMuted = Color(0xFF9DB8A8);
  static const Color darkGold = Color(0xFFD4A94E);
  static const Color darkOnGold = Color(0xFF0C1B16);
  static const Color darkEmerald = Color(0xFF1E7A5A);
  static const Color darkOnEmerald = Color(0xFFFFFFFF);
  static const Color darkBorder = Color(0xFF23493B);
  static const Color darkError = Color(0xFFF2B8B5);
  static const Color darkOnError = Color(0xFF601410);

  static const MushafColors light = MushafColors(
    background: lightBackground,
    surface: lightSurface,
    card: lightCard,
    textPrimary: lightTextPrimary,
    textMuted: lightTextMuted,
    gold: lightGold,
    onGold: lightOnGold,
    emerald: lightEmerald,
    onEmerald: lightOnEmerald,
    border: lightBorder,
    error: lightError,
    onError: lightOnError,
  );

  static const MushafColors dark = MushafColors(
    background: darkBackground,
    surface: darkSurface,
    card: darkCard,
    textPrimary: darkTextPrimary,
    textMuted: darkTextMuted,
    gold: darkGold,
    onGold: darkOnGold,
    emerald: darkEmerald,
    onEmerald: darkOnEmerald,
    border: darkBorder,
    error: darkError,
    onError: darkOnError,
  );

  @override
  MushafColors copyWith({
    Color? background,
    Color? surface,
    Color? card,
    Color? textPrimary,
    Color? textMuted,
    Color? gold,
    Color? onGold,
    Color? emerald,
    Color? onEmerald,
    Color? border,
    Color? error,
    Color? onError,
  }) {
    return MushafColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      card: card ?? this.card,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      gold: gold ?? this.gold,
      onGold: onGold ?? this.onGold,
      emerald: emerald ?? this.emerald,
      onEmerald: onEmerald ?? this.onEmerald,
      border: border ?? this.border,
      error: error ?? this.error,
      onError: onError ?? this.onError,
    );
  }

  @override
  MushafColors lerp(ThemeExtension<MushafColors>? other, double t) {
    if (other is! MushafColors) return this;
    return MushafColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      card: Color.lerp(card, other.card, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
      emerald: Color.lerp(emerald, other.emerald, t)!,
      onEmerald: Color.lerp(onEmerald, other.onEmerald, t)!,
      border: Color.lerp(border, other.border, t)!,
      error: Color.lerp(error, other.error, t)!,
      onError: Color.lerp(onError, other.onError, t)!,
    );
  }
}

/// Radius scale tokens: 12 / 16 / 20 / 24.
abstract final class MushafRadius {
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;

  static const BorderRadius borderSm = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius borderMd = BorderRadius.all(Radius.circular(md));
  static const BorderRadius borderLg = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius borderXl = BorderRadius.all(Radius.circular(xl));
}

/// 8pt spacing grid tokens: 8 / 16 / 24.
abstract final class MushafSpacing {
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
}

extension MushafThemeContext on BuildContext {
  MushafColors get mushafColors {
    final ext = Theme.of(this).extension<MushafColors>();
    if (ext != null) return ext;
    return Theme.of(this).brightness == Brightness.dark
        ? MushafColors.dark
        : MushafColors.light;
  }
}
