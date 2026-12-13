import 'package:flutter/material.dart';

import '../data/models.dart';
import '../features/admin/admin_login_page.dart';
import '../features/admin/admin_shell_page.dart';
import '../features/petugas/peta_laporan_petugas_page.dart';
import '../features/petugas/petugas_shell_page.dart';
import '../features/warga/auth/auth_page.dart';
import '../features/warga/auth/lupa_sandi_page.dart';
import '../features/warga/laporan/form_laporan_page.dart';
import '../features/warga/onboarding/onboarding_page.dart';
import '../features/warga/onboarding/pilih_peran_page.dart';
import '../features/warga/petugas/notifikasi_page.dart';
import '../features/warga/petugas/pengajuan_petugas_page.dart';
import '../features/warga/petugas/status_verifikasi_page.dart';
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
  static const petugas = '/petugas';
  static const petaPetugas = '/petugas/peta';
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
  SaberRoutes.warga: (_) => const WargaShell(),
  SaberRoutes.petugas: (_) => const PetugasShellPage(),
  SaberRoutes.petaPetugas: (_) => const PetaLaporanPetugasPage(),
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
