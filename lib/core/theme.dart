import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Warna dan jarak Saber, sesuai `design.md`.
class SaberColors {
  static const brandBackground = Color(0xFF5AB13C);
  static const primary = Color(0xFF4A9A2C);
  static const primaryDark = Color(0xFF2F7A2A);
  static const accent = Color(0xFF1F8C7A);
  static const primaryTint = Color(0xFFEAF5E3);
  static const surface = Color(0xFFFFFFFF);
  static const textPrimary = Color(0xFF1F2937);
  static const textSecondary = Color(0xFF9AA1AD);
  static const border = Color(0xFFDADDE4);
  static const disabled = Color(0xFFC9CDD8);

  /// Warna status laporan, dipakai sama di daftar, detail, peta, dan dashboard.
  static const statusDilaporkan = Color(0xFF3B82F6);
  static const statusDiverifikasi = Color(0xFF1F8C7A);
  static const statusDiangkut = Color(0xFFF59E0B);
  static const statusSelesai = Color(0xFF4A9A2C);
  static const statusDitolak = Color(0xFF9AA1AD);
  static const statusTerlambat = Color(0xFFDC2626);
}

/// Kelipatan jarak 4 yang dipakai di seluruh layar.
class SaberSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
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
    textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
      bodyColor: SaberColors.textPrimary,
      displayColor: SaberColors.textPrimary,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        backgroundColor: SaberColors.primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        foregroundColor: SaberColors.primary,
        side: const BorderSide(color: SaberColors.primary, width: 1.5),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: SaberColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28),
        borderSide: const BorderSide(color: SaberColors.primary, width: 1.5),
      ),
    ),
  );
}
