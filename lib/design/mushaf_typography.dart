import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:moshaf_app/design/mushaf_tokens.dart';

/// Typography scale using bundled Cairo (UI) and Amiri (Quran/ayah) fonts.
///
/// Scaled text styles rely solely on `flutter_screenutil`'s `.sp` so system
/// accessibility `textScaler` preferences are respected.
abstract final class MushafTypography {
  static const String uiFontFamily = 'Cairo';
  static const String quranFontFamily = 'Amiri';

  static const double headlineSize = 22.0;
  static const double titleSize = 18.0;
  static const double bodySize = 15.0;
  static const double captionSize = 12.0;
  static const double quranSize = 24.0;

  /// Base [TextTheme] for [ThemeData] (does not require [ScreenUtilInit]).
  static TextTheme baseTextTheme(MushafColors colors) {
    return TextTheme(
      headlineSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: headlineSize,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: titleSize,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: bodySize,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: captionSize,
        fontWeight: FontWeight.w600,
        color: colors.textMuted,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: bodySize,
        fontWeight: FontWeight.w700,
        color: colors.onGold,
      ),
    );
  }

  static TextStyle headline({Color? color, FontWeight? fontWeight}) =>
      TextStyle(
        fontFamily: uiFontFamily,
        fontSize: headlineSize.sp,
        fontWeight: fontWeight ?? FontWeight.w700,
        color: color,
      );

  static TextStyle title({Color? color, FontWeight? fontWeight}) => TextStyle(
        fontFamily: uiFontFamily,
        fontSize: titleSize.sp,
        fontWeight: fontWeight ?? FontWeight.w700,
        color: color,
      );

  static TextStyle body({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize,
    double? height,
  }) =>
      TextStyle(
        fontFamily: uiFontFamily,
        fontSize: (fontSize ?? bodySize).sp,
        fontWeight: fontWeight ?? FontWeight.w400,
        color: color,
        height: height,
      );

  static TextStyle caption({Color? color, FontWeight? fontWeight}) => TextStyle(
        fontFamily: uiFontFamily,
        fontSize: captionSize.sp,
        fontWeight: fontWeight ?? FontWeight.w600,
        color: color,
      );

  static TextStyle quran({
    Color? color,
    FontWeight? fontWeight,
    double? fontSize,
    double? height,
  }) =>
      TextStyle(
        fontFamily: quranFontFamily,
        fontSize: (fontSize ?? quranSize).sp,
        fontWeight: fontWeight ?? FontWeight.w400,
        color: color,
        height: height ?? 1.9,
      );
}
