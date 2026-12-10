import 'package:flutter/material.dart';

import '../features/warga/auth/auth_page.dart';
import '../features/warga/auth/lupa_sandi_page.dart';
import '../features/warga/laporan/form_laporan_page.dart';
import '../features/warga/onboarding/onboarding_page.dart';
import '../features/warga/onboarding/pilih_peran_page.dart';
import '../features/warga/shell/warga_shell_page.dart';
import '../features/warga/splash/splash_page.dart';

/// Rute aplikasi Saber.
class SaberRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const pilihPeran = '/pilih-peran';
  static const login = '/login';
  static const lupaSandi = '/lupa-sandi';
  static const warga = '/warga';
  static const formLaporan = '/form-laporan';
}

/// Peta rute ke layar.
Map<String, WidgetBuilder> buildSaberRoutes() => {
  SaberRoutes.splash: (_) => const SplashPage(),
  SaberRoutes.onboarding: (_) => const OnboardingPage(),
  SaberRoutes.pilihPeran: (_) => const PilihPeranPage(),
  SaberRoutes.login: (_) => const AuthPage(),
  SaberRoutes.lupaSandi: (_) => const LupaSandiPage(),
  SaberRoutes.warga: (_) => const WargaShell(),
  SaberRoutes.formLaporan: (_) => const FormLaporanPage(),
};
