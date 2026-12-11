import 'package:flutter/material.dart';

import '../features/warga/auth/auth_page.dart';
import '../features/warga/auth/lupa_sandi_page.dart';
import '../features/warga/laporan/form_laporan_page.dart';
import '../features/warga/onboarding/onboarding_page.dart';
import '../features/warga/onboarding/pilih_peran_page.dart';
import '../features/warga/petugas/kode_undangan_page.dart';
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
  static const formLaporan = '/form-laporan';
  static const kodeUndangan = '/kode-undangan';
  static const pengajuanPetugas = '/pengajuan-petugas';
  static const statusVerifikasi = '/status-verifikasi';
  static const notifikasi = '/notifikasi';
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
  SaberRoutes.kodeUndangan: (_) => const KodeUndanganPage(),
  SaberRoutes.pengajuanPetugas: (_) => const PengajuanPetugasPage(),
  SaberRoutes.statusVerifikasi: (_) => const StatusVerifikasiPage(),
  SaberRoutes.notifikasi: (_) => const NotifikasiPage(),
};
