import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:saber/models/laporan.dart';
import 'package:saber/services/repositories.dart';

/// Keadaan bersama layar: daftar laporan, status memuat, dan pesan error.
///
/// Layar membaca state ini lewat `provider`, jadi data tidak diunduh berulang
/// di tiap halaman dan setiap perubahan langsung tampil di mana saja state ini
/// dipakai.
class SaberState extends ChangeNotifier {
  SaberState(this.repository) : sedangMemuat = true;

  /// Sumber data yang dipakai state ini.
  final SaberRepository repository;

  bool sedangMemuat = true;
  String? pesanError;
  List<Report> laporan = const <Report>[];

  /// Muat daftar semua laporan, terbaru di atas.
  Future<void> muatLaporan() async {
    sedangMemuat = true;
    pesanError = null;
    // Notifikasi ditunda satu langkah supaya aman dipanggil saat layar
    // sedang dibangun.
    scheduleMicrotask(notifyListeners);

    try {
      final List<Report> hasil = await repository.daftarLaporan();
      laporan = List<Report>.of(hasil)
        ..sort((Report a, Report b) => b.dibuatPada.compareTo(a.dibuatPada));
      sedangMemuat = false;
    } on Exception catch (error) {
      pesanError = petakanErrorLaporan(error);
      sedangMemuat = false;
    }
    notifyListeners();
  }

  /// Hapus satu laporan dari daftar dan dari sumber data.
  Future<void> hapusLaporan(String laporanId) async {
    await repository.hapusLaporan(laporanId);
    laporan = laporan.where((Report r) => r.id != laporanId).toList();
    notifyListeners();
  }
}

/// Terjemahkan error sumber data jadi pesan yang enak dibaca pengguna.
String petakanErrorLaporan(Exception error) {
  final String pesan = error.toString();
  if (pesan.contains('42501') || pesan.toLowerCase().contains('permission')) {
    return 'Akun Anda belum memiliki akses petugas untuk melihat semua laporan.';
  }
  return 'Gagal memuat daftar laporan. Periksa koneksi internet lalu coba lagi.';
}
