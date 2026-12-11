import 'package:flutter/material.dart';

/// Warna dan jarak Saber, sesuai `design.md` dan design system Google Stitch.
class SaberColors {
  static const brandBackground = Color(0xFF5AB13C);
  static const primary = Color(0xFF4A9A2C);
  static const primaryDark = Color(0xFF2F7A2A);
  static const accent = Color(0xFF1F8C7A);
  static const secondary = Color(0xFF006B5C);
  static const primaryTint = Color(0xFFEAF5E3);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceContainer = Color(0xFFF7FFED);
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF9AA1AD);
  static const textVariant = Color(0xFF555F6F);
  static const border = Color(0xFFDADDE4);
  static const disabled = Color(0xFFC9CDD8);
  static const onPrimary = Color(0xFFFFFFFF);

  /// Warna status laporan, dipakai sama di daftar, detail, peta, dan dashboard.
  static const statusDilaporkan = Color(0xFF3B82F6);
  static const statusDiverifikasi = Color(0xFF1F8C7A);
  static const statusDiangkut = Color(0xFFF59E0B);
  static const statusSelesai = Color(0xFF4A9A2C);
  static const statusDitolak = Color(0xFF9AA1AD);
  static const statusTerlambat = Color(0xFFDC2626);
}

/// Skala tipografi Saber (Plus Jakarta Sans).
class SaberTypography {
  static TextStyle _style(double size, double height, FontWeight weight, double spacing) =>
      TextStyle(
        fontFamily: 'PlusJakartaSans',
        fontSize: size,
        height: height / size,
        fontWeight: weight,
        letterSpacing: spacing,
      );

  static TextStyle get displayLg => _style(32, 38, FontWeight.w700, -0.5);
  static TextStyle get headlineLg => _style(22, 28, FontWeight.w600, -0.25);
  static TextStyle get titleLg => _style(18, 24, FontWeight.w600, 0);
  static TextStyle get titleMd => _style(16, 22, FontWeight.w500, 0);
  static TextStyle get bodyMd => _style(14, 21, FontWeight.w400, 0);
  static TextStyle get labelLg => _style(15, 20, FontWeight.w600, 0.1);
  static TextStyle get labelSm => _style(12, 16, FontWeight.w400, 0.1);

  /// Gaya monospace untuk nomor tiket dan koordinat.
  static TextStyle get monoMd => TextStyle(
    fontFamily: 'FiraCode',
    fontSize: 14,
    height: 20 / 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );
}

/// Sudut membulat Saber.
class SaberRadius {
  static const sm = 12.0;
  static const md = 20.0;
  static const lg = 24.0;
  static const xl = 28.0;
}

/// Kelipatan jarak 4 yang dipakai di seluruh layar.
class SaberSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double pageMargin = 20;
}

ThemeData buildSaberTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: SaberColors.primary,
      primary: SaberColors.primary,
      secondary: SaberColors.accent,
      surface: SaberColors.surface,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontFamily: 'PlusJakartaSans'),
    ).apply(
      bodyColor: SaberColors.textPrimary,
      displayColor: SaberColors.textPrimary,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        backgroundColor: SaberColors.primary,
        textStyle: SaberTypography.labelLg,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        foregroundColor: SaberColors.primary,
        side: const BorderSide(color: SaberColors.primary, width: 1.5),
        textStyle: SaberTypography.labelLg,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(SaberRadius.xl),
        borderSide: const BorderSide(color: SaberColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(SaberRadius.xl),
        borderSide: const BorderSide(color: SaberColors.primary, width: 1.5),
      ),
    ),
  );
}
