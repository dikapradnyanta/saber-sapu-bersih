import 'package:flutter/material.dart';

import 'package:saber/models.dart';
import 'package:saber/screens/admin/admin_login_page.dart';
import 'package:saber/screens/admin/admin_shell_page.dart';
import 'package:saber/screens/app_shell_page.dart';
import 'package:saber/screens/petugas/peta_laporan_petugas_page.dart';
import 'package:saber/screens/warga/auth/auth_page.dart';
import 'package:saber/screens/warga/auth/lupa_sandi_page.dart';
import 'package:saber/screens/warga/laporan/form_laporan_page.dart';
import 'package:saber/screens/warga/onboarding/onboarding_page.dart';
import 'package:saber/screens/warga/onboarding/pilih_peran_page.dart';
import 'package:saber/screens/warga/petugas/notifikasi_page.dart';
import 'package:saber/screens/warga/petugas/pengajuan_petugas_page.dart';
import 'package:saber/screens/warga/petugas/status_verifikasi_page.dart';
import 'package:saber/screens/warga/splash/splash_page.dart';
import 'package:saber/widgets.dart';
/// Rute aplikasi SaBer.
class SaberRoutes {
  static const splash = '/';
  static const onboarding = '/onboarding';
  static const pilihPeran = '/pilih-peran';
  static const login = '/login';
  static const lupaSandi = '/lupa-sandi';
  static const warga = '/warga';
  static const petugas = '/petugas';
  static const petaPetugas = '/petugas/peta';
  static const peta = '/peta';
  static const formLaporan = '/form-laporan';
  static const aktivasiPetugas = '/aktivasi-petugas';
  static const statusVerifikasi = '/status-verifikasi';
  static const notifikasi = '/notifikasi';
  static const admin = '/admin';
  static const adminLogin = '/admin-login';
}

/// Peta rute ke layar.
Map<String, WidgetBuilder> buildSaberRoutes() => {
  SaberRoutes.splash: (_) => const SplashPage(),
  SaberRoutes.onboarding: (_) => const OnboardingPage(),
  SaberRoutes.pilihPeran: (_) => const PilihPeranPage(),
  SaberRoutes.login: (_) => const AuthPage(),
  SaberRoutes.lupaSandi: (_) => const LupaSandiPage(),
  SaberRoutes.warga: (_) => const AppShellPage(peran: UserRole.warga),
  SaberRoutes.petugas: (_) => const AppShellPage(peran: UserRole.petugas),
  SaberRoutes.petaPetugas: (_) => const PetaLaporanPetugasPage(),
  SaberRoutes.peta: (BuildContext context) => PetaLaporanPetugasPage(
    leading: SaberHeaderIconButton(
      ikon: Icons.chevron_left,
      onPressed: () => Navigator.of(context).maybePop(),
    ),
  ),
  SaberRoutes.formLaporan: (_) => const FormLaporanPage(),
  SaberRoutes.aktivasiPetugas: (_) => const AktivasiPetugasPage(),
  SaberRoutes.statusVerifikasi: (_) => const StatusVerifikasiPage(),
  SaberRoutes.notifikasi: (_) => const NotifikasiPage(),
  SaberRoutes.admin: (_) => const AdminHomePage(),
  SaberRoutes.adminLogin: (_) => const AdminLoginPage(),
};

/// Layar pertama setelah masuk, sesuai peran akun.
String ruteUntukPeran(UserRole peran) => switch (peran) {
      UserRole.admin => SaberRoutes.admin,
      UserRole.petugas => SaberRoutes.petugas,
      UserRole.warga => SaberRoutes.warga,
    };
