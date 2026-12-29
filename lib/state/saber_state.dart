import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:saber/models/laporan.dart';
import 'package:saber/services/local/penyimpanan_lokal.dart';
import 'package:saber/services/repositories.dart';

/// Keadaan bersama layar: daftar laporan, status memuat, dan pesan error.
///
/// Menggunakan pola offline-first + lazy background sync + optimistic UI:
/// 1. Menampilkan cache lokal terlebih dahulu agar UI langsung responsif.
/// 2. Menyinkronkan data terbaru dari server di latar belakang.
/// 3. Memperbarui UI secara optimistik saat ada mutasi lokal.
class SaberState extends ChangeNotifier {
  SaberState(
    this.repository, {
    PenyimpananLokal penyimpananLokal = const PenyimpananLokal(),
  })  : _lokal = penyimpananLokal,
        sedangMemuat = true {
    _langganan = repository.watchLaporan().listen((_) {
      sinkronkanDiLatar();
    });
  }

  /// Sumber data yang dipakai state ini.
  final SaberRepository repository;
  final PenyimpananLokal _lokal;
  StreamSubscription<void>? _langganan;

  bool sedangMemuat = true;
  bool sedangMenyinkronkan = false;
  String? pesanError;
  List<Report> laporan = const <Report>[];

  static List<Report> _urutTerbaru(Iterable<Report> sumber) =>
      List<Report>.of(sumber)
        ..sort((Report a, Report b) => b.dibuatPada.compareTo(a.dibuatPada));

  /// Muat daftar semua laporan (offline-first, lalu sinkronkan di latar).
  Future<void> muatLaporan() async {
    pesanError = null;

    if (laporan.isEmpty) {
      sedangMemuat = true;
      scheduleMicrotask(notifyListeners);
      unawaited(_muatCacheJikaKosong());
    }

    await sinkronkanDiLatar();
  }

  Future<void> _muatCacheJikaKosong() async {
    final List<Report> cache = await _lokal.bacaLaporan();
    if (cache.isNotEmpty && laporan.isEmpty) {
      laporan = _urutTerbaru(cache);
      sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Sinkronkan data dari server di latar belakang tanpa menghapus data tampil.
  Future<void> sinkronkanDiLatar() async {
    if (sedangMenyinkronkan) return;
    sedangMenyinkronkan = true;

    try {
      final List<Report> hasil = await repository.daftarLaporan();
      laporan = _urutTerbaru(hasil);
      pesanError = null;
      sedangMemuat = false;
      unawaited(_lokal.simpanLaporan(laporan));
    } on Exception catch (error) {
      if (laporan.isEmpty) {
        pesanError = petakanErrorLaporan(error);
      }
      sedangMemuat = false;
    } finally {
      sedangMenyinkronkan = false;
    }
    notifyListeners();
  }

  /// Terapkan laporan baru atau perubahan status secara optimistik ke UI & cache.
  void terapkanOptimistik(Report laporanBaru) {
    final List<Report> salinan = List<Report>.of(laporan);
    final int indeks = salinan.indexWhere((Report r) => r.id == laporanBaru.id);
    if (indeks >= 0) {
      salinan[indeks] = laporanBaru;
    } else {
      salinan.insert(0, laporanBaru);
    }
    laporan = _urutTerbaru(salinan);
    sedangMemuat = false;
    pesanError = null;
    notifyListeners();
    unawaited(_lokal.simpanLaporan(laporan));
  }

  /// Hapus satu laporan secara optimistik, rollback jika server gagal.
  Future<void> hapusLaporan(String laporanId) async {
    final List<Report> sebelum = laporan;
    laporan = laporan.where((Report r) => r.id != laporanId).toList();
    notifyListeners();
    unawaited(_lokal.simpanLaporan(laporan));

    try {
      await repository.hapusLaporan(laporanId);
    } catch (_) {
      laporan = sebelum;
      notifyListeners();
      unawaited(_lokal.simpanLaporan(sebelum));
      rethrow;
    }
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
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
