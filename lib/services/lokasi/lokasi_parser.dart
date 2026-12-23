import 'dart:convert';

import 'package:latlong2/latlong.dart';

import 'lokasi_models.dart';

/// Mengubah jawaban JSON dari Nominatim menjadi model SaBer.
///
/// Dipisah dari [LokasiService] supaya aturan parsing bisa diuji tanpa
/// menyentuh jaringan.
class LokasiParser {
  const LokasiParser._();

  /// Mengubah jawaban pencarian Nominatim menjadi daftar hasil.
  ///
  /// Baris tanpa koordinat yang valid dilewati.
  static List<HasilAlamat> parseCari(String body, {String fallback = ''}) {
    final dynamic data = jsonDecode(body);
    if (data is! List) return const <HasilAlamat>[];

    final List<HasilAlamat> hasil = <HasilAlamat>[];
    for (final dynamic item in data) {
      if (item is! Map) continue;
      final double? lat = double.tryParse(item['lat'].toString());
      final double? lon = double.tryParse(item['lon'].toString());
      if (lat == null || lon == null) continue;
      final String? label = item['display_name'] as String?;
      hasil.add(HasilAlamat(
        label: (label == null || label.trim().isEmpty) ? fallback : label,
        titik: LatLng(lat, lon),
      ));
    }
    return hasil;
  }

  /// Mengubah jawaban reverse geocoding Nominatim menjadi satu alamat.
  ///
  /// Null kalau jawabannya tidak punya nama jalan.
  static String? parseAlamat(String body) {
    final dynamic data = jsonDecode(body);
    if (data is! Map) return null;
    final String? nama = data['display_name'] as String?;
    return (nama == null || nama.trim().isEmpty) ? null : nama;
  }

  /// Membaca alamat ringkas dari jawaban reverse geocoding Nominatim.
  ///
  /// Kecamatan diambil dari `town` (atau turunannya kalau `town` cuma nama
  /// kota), jalan dari `road` plus nomor rumah kalau ada.
  static AlamatRingkas? parseAlamatRingkas(String body) {
    final dynamic data = jsonDecode(body);
    if (data is! Map) return null;
    final dynamic addr = data['address'];
    if (addr is! Map) return null;

    final String? jalan = _alamatJalan(addr);
    final String? kecamatan = _alamatKecamatan(addr);
    if (jalan == null || kecamatan == null) return null;
    return AlamatRingkas(kecamatan: kecamatan, jalan: jalan);
  }

  /// Nama jalan dengan nomor rumah, kalau ada.
  static String? _alamatJalan(Map<dynamic, dynamic> addr) {
    final String? jalan = _teks(addr['road']);
    if (jalan == null) return null;
    final String? nomor = _teks(addr['house_number']);
    return nomor == null ? jalan : '$jalan No. $nomor';
  }

  /// Kecamatan dari `town`, lalu turunannya kalau `town` cuma nama kota.
  static String? _alamatKecamatan(Map<dynamic, dynamic> addr) {
    for (final String kunci in <String>[
      'town',
      'city_district',
      'suburb',
      'village',
      'city',
    ]) {
      final String? nilai = _teks(addr[kunci]);
      if (nilai == null) continue;
      // "Denpasar" adalah kota, bukan kecamatan. Lanjut ke field berikutnya.
      if (nilai.toLowerCase() == 'denpasar') continue;
      return nilai;
    }
    return null;
  }

  static String? _teks(dynamic nilai) {
    if (nilai is! String) return null;
    final String teks = nilai.trim();
    return teks.isEmpty ? null : teks;
  }
}
