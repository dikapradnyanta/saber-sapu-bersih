import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'gps_service.dart';
import 'lokasi_models.dart';
import 'lokasi_parser.dart';

/// Layanan lokasi SaBer: pencarian & reverse geocoding (OpenStreetMap
/// Nominatim) plus akses GPS device.
///
/// Tidak memakai API key. Semua permintaan dikirim dengan User-Agent supaya
/// sesuai kebijakan penggunaan Nominatim.
class LokasiService {
  const LokasiService();

  static const String _dasar = 'https://nominatim.openstreetmap.org';
  static const Map<String, String> _kepala = {
    'User-Agent': 'Saber/1.0 (com.kelompok4.saber)',
    'Accept-Language': 'id',
  };

  static const GpsService _gps = GpsService();

  /// Mencari alamat berdasarkan teks yang diketik pengguna.
  ///
  /// Mengembalikan daftar kosong kalau tidak ada hasil atau jaringan gagal.
  Future<List<HasilAlamat>> cariAlamat(String kueri) async {
    final String teks = kueri.trim();
    if (teks.length < 3) return const <HasilAlamat>[];

    try {
      final Uri uri = Uri.parse('$_dasar/search').replace(
        queryParameters: <String, String>{
          'q': teks,
          'format': 'jsonv2',
          'addressdetails': '1',
          'limit': '8',
          'countrycodes': 'id',
        },
      );
      final http.Response res = await http
          .get(uri, headers: _kepala)
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return const <HasilAlamat>[];
      return LokasiParser.parseCari(res.body, fallback: teks);
    } catch (_) {
      return const <HasilAlamat>[];
    }
  }

  /// Mengubah koordinat menjadi alamat yang bisa dibaca.
  ///
  /// Null kalau jaringan gagal atau tidak ada alamat di titik itu.
  Future<String?> alamatDariKoordinat(LatLng titik) async {
    try {
      final http.Response res = await _reverse(titik);
      if (res.statusCode != 200) return null;
      return LokasiParser.parseAlamat(res.body);
    } catch (_) {
      return null;
    }
  }

  /// Alamat ringkas dari koordinat: kecamatan dan nama jalan saja.
  ///
  /// Dipakai header beranda, jadi alamatnya perlu pendek. Null kalau
  /// jaringan gagal atau Nominatim tidak punya nama jalan.
  Future<AlamatRingkas?> alamatRingkasDariKoordinat(LatLng titik) async {
    try {
      final http.Response res = await _reverse(titik);
      if (res.statusCode != 200) return null;
      return LokasiParser.parseAlamatRingkas(res.body);
    } catch (_) {
      return null;
    }
  }

  /// Membaca posisi GPS device.
  ///
  /// Minta izin lokasi lebih dulu kalau belum diberikan.
  Future<({LatLng? titik, GagalLokasi? gagal})> posisiSaya() =>
      _gps.posisiSaya();

  /// Mengubah jawaban pencarian Nominatim menjadi daftar hasil.
  ///
  /// Baris tanpa koordinat yang valid dilewati.
  static List<HasilAlamat> parseCari(String body, {String fallback = ''}) =>
      LokasiParser.parseCari(body, fallback: fallback);

  /// Mengubah jawaban reverse geocoding Nominatim menjadi satu alamat.
  ///
  /// Null kalau jawabannya tidak punya nama jalan.
  static String? parseAlamat(String body) => LokasiParser.parseAlamat(body);

  /// Membaca alamat ringkas dari jawaban reverse geocoding Nominatim.
  ///
  /// Kecamatan diambil dari `town` (atau turunannya kalau `town` cuma nama
  /// kota), jalan dari `road` plus nomor rumah kalau ada.
  static AlamatRingkas? parseAlamatRingkas(String body) =>
      LokasiParser.parseAlamatRingkas(body);

  /// Permintaan reverse geocoding untuk satu titik.
  Future<http.Response> _reverse(LatLng titik) {
    final Uri uri = Uri.parse('$_dasar/reverse').replace(
      queryParameters: <String, String>{
        'lat': titik.latitude.toString(),
        'lon': titik.longitude.toString(),
        'format': 'jsonv2',
        'zoom': '18',
        'addressdetails': '1',
      },
    );
    return http
        .get(uri, headers: _kepala)
        .timeout(const Duration(seconds: 12));
  }
}
