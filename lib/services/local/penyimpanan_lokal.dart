import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:saber/models/laporan.dart';

/// Penyimpanan laporan di perangkat (SharedPreferences).
///
/// Data yang disimpan di sini tetap ada setelah aplikasi ditutup dan dibuka
/// lagi, jadi laporan yang sudah dikirim tidak hilang saat aplikasi mati.
class PenyimpananLokal {
  const PenyimpananLokal();

  /// Kunci tempat daftar laporan disimpan.
  static const String kunciLaporan = 'saber.laporan.v1';

  /// Baca semua laporan yang tersimpan di perangkat.
  ///
  /// Daftar kosong kalau belum ada data, penyimpanan tidak tersedia, atau rusak.
  Future<List<Report>> bacaLaporan() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? mentah = prefs.getString(kunciLaporan);
      if (mentah == null || mentah.isEmpty) return <Report>[];
      final dynamic data = jsonDecode(mentah);
      if (data is! List) return <Report>[];
      return data
          .whereType<Map<String, dynamic>>()
          .map(Report.fromMap)
          .toList();
    } catch (_) {
      return <Report>[];
    }
  }

  /// Simpan daftar laporan ke perangkat, menimpa data sebelumnya.
  Future<void> simpanLaporan(List<Report> laporan) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String mentah = jsonEncode(
        laporan.map((Report r) => r.toMap()).toList(),
      );
      await prefs.setString(kunciLaporan, mentah);
    } catch (_) {
      // Abaikan jika penyimpanan lokal tidak tersedia (mis. di test terisolasi).
    }
  }

  /// Hapus satu laporan dari perangkat.
  Future<void> hapusLaporan(String id) async {
    final List<Report> laporan = await bacaLaporan();
    laporan.removeWhere((Report r) => r.id == id);
    await simpanLaporan(laporan);
  }
}
