import 'package:flutter/material.dart';

const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'http://127.0.0.1:8000',
);

const primaryBrown = Color(0xFFFF385C);
const primaryBrownDark = Color(0xFF222222);
const nudeSurface = Color(0xFFFFFFFF);
const nudeAccent = Color(0xFFDDDDDD);
const nudeAccentSoft = Color(0xFFF7F7F7);
const nudeTextMuted = Color(0xFF6A6A6A);
const successSurface = Color(0xFFFFF1F4);
const successBorder = Color(0xFFFFD1DA);
const errorSurface = Color(0xFFFFF1EE);
const errorBorder = Color(0xFFC13515);
const errorText = Color(0xFFC13515);

const surfaceStrong = Color(0xFFF2F2F2);
const bodyText = Color(0xFF3F3F3F);
const onPrimary = Color(0xFFFFFFFF);
const shadowSoft = Color(0x11000000);
const shadowLow = Color(0x12000000);
const shadowMedium = Color(0x14000000);
const shadowStrong = Color(0x18000000);

const appFontFamily = 'Inter';
const appFontFallback = <String>[
  'Circular',
  '-apple-system',
  'BlinkMacSystemFont',
  'Roboto',
  'Helvetica Neue',
  'Arial',
  'sans-serif',
];

ThemeData buildAppTheme() {
  final baseTheme = ThemeData(useMaterial3: true, brightness: Brightness.light);
  final textTheme = baseTheme.textTheme
      .apply(
        fontFamily: appFontFamily,
        fontFamilyFallback: appFontFallback,
        bodyColor: bodyText,
        displayColor: primaryBrownDark,
      )
      .copyWith(
        displayLarge: const TextStyle(
          fontSize: 28,
          height: 1.43,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        displayMedium: const TextStyle(
          fontSize: 22,
          height: 1.18,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        displaySmall: const TextStyle(
          fontSize: 21,
          height: 1.43,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        headlineMedium: const TextStyle(
          fontSize: 28,
          height: 1.43,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        headlineSmall: const TextStyle(
          fontSize: 20,
          height: 1.2,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        titleLarge: const TextStyle(
          fontSize: 22,
          height: 1.18,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        titleMedium: const TextStyle(
          fontSize: 16,
          height: 1.25,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        titleSmall: const TextStyle(
          fontSize: 16,
          height: 1.25,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        bodyLarge: const TextStyle(
          fontSize: 16,
          height: 1.5,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          color: bodyText,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
          height: 1.43,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          color: bodyText,
        ),
        bodySmall: const TextStyle(
          fontSize: 13,
          height: 1.23,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          color: nudeTextMuted,
        ),
        labelLarge: const TextStyle(
          fontSize: 16,
          height: 1.25,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          color: onPrimary,
        ),
        labelMedium: const TextStyle(
          fontSize: 14,
          height: 1.29,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
        labelSmall: const TextStyle(
          fontSize: 11,
          height: 1.18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
          color: primaryBrownDark,
        ),
      );

  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: nudeSurface,
    colorScheme: ColorScheme.fromSeed(
      seedColor: primaryBrown,
      brightness: Brightness.light,
      surface: nudeSurface,
      primary: primaryBrown,
      onPrimary: onPrimary,
      error: errorText,
      onSurface: primaryBrownDark,
    ),
    textTheme: textTheme,
    fontFamily: appFontFamily,
    fontFamilyFallback: appFontFallback,
    dividerTheme: const DividerThemeData(color: nudeAccent),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      labelStyle: textTheme.labelMedium?.copyWith(color: nudeTextMuted),
      hintStyle: textTheme.bodyLarge?.copyWith(color: nudeTextMuted),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: nudeAccent),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: nudeAccent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: primaryBrownDark, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: errorText),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: errorText, width: 2),
      ),
    ),
  );
}
