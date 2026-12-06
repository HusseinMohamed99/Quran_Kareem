import 'package:flutter/material.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';
import 'package:moshaf_app/design/mushaf_typography.dart';

/// Light and dark [ThemeData] builders for Mushaf Noor.
abstract final class MushafTheme {
  static final ThemeData light = _build(
    brightness: Brightness.light,
    colors: MushafColors.light,
  );

  static final ThemeData dark = _build(
    brightness: Brightness.dark,
    colors: MushafColors.dark,
  );

  static ThemeData _build({
    required Brightness brightness,
    required MushafColors colors,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.gold,
      onPrimary: colors.onGold,
      secondary: colors.emerald,
      onSecondary: colors.onEmerald,
      error: colors.error,
      onError: colors.onError,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      outline: colors.border,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: MushafTypography.uiFontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      dividerColor: colors.border,
      textTheme: MushafTypography.baseTextTheme(colors),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: MushafTypography.uiFontFamily,
          fontSize: MushafTypography.titleSize,
          fontWeight: FontWeight.w700,
          color: colors.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: MushafRadius.borderMd,
          side: BorderSide(color: colors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(
          fontFamily: MushafTypography.uiFontFamily,
          fontSize: 14.0,
          color: colors.textMuted,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: MushafSpacing.md,
          vertical: MushafSpacing.sm + 4,
        ),
        border: OutlineInputBorder(
          borderRadius: MushafRadius.borderMd,
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: MushafRadius.borderMd,
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: MushafRadius.borderMd,
          borderSide: BorderSide(color: colors.gold, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colors.gold,
          foregroundColor: colors.onGold,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: MushafSpacing.lg,
            vertical: MushafSpacing.sm + 4,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: MushafRadius.borderMd,
          ),
          textStyle: const TextStyle(
            fontFamily: MushafTypography.uiFontFamily,
            fontSize: MushafTypography.bodySize,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      iconTheme: IconThemeData(
        color: isDark ? colors.gold : colors.textPrimary,
      ),
      extensions: <ThemeExtension<dynamic>>[
        colors,
      ],
    );
  }
}
