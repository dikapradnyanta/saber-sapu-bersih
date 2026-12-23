import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'lokasi.dart';

/// Alamat terakhir yang berhasil dideteksi, disimpan di perangkat.
///
/// Dipakai sebagai cadangan kalau GPS atau geocoding sedang gagal, supaya
/// header beranda tidak kosong. Disimpan per perangkat, bukan per akun.
class CacheAlamat {
  const CacheAlamat._();

  static const String _kunci = 'saber.alamat.terkini';

  /// Membaca alamat tersimpan. Null kalau belum pernah ada.
  static Future<AlamatRingkas?> baca() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? mentah = prefs.getString(_kunci);
      if (mentah == null || mentah.isEmpty) return null;
      final dynamic data = jsonDecode(mentah);
      if (data is! Map) return null;
      final dynamic kecamatan = data['kecamatan'];
      final dynamic jalan = data['jalan'];
      if (kecamatan is! String || jalan is! String) return null;
      if (kecamatan.isEmpty || jalan.isEmpty) return null;
      return AlamatRingkas(kecamatan: kecamatan, jalan: jalan);
    } catch (_) {
      return null;
    }
  }

  /// Menyimpan alamat terbaru supaya bisa dipakai lagi lain waktu.
  static Future<void> simpan(AlamatRingkas alamat) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kunci,
        jsonEncode(<String, String>{
          'kecamatan': alamat.kecamatan,
          'jalan': alamat.jalan,
        }),
      );
    } catch (_) {
      // Gagal menyimpan tidak boleh menggagalkan deteksi lokasi.
    }
  }
}
