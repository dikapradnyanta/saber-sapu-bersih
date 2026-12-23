import 'package:latlong2/latlong.dart';

/// Hasil pencarian alamat dari Nominatim.
class HasilAlamat {
  const HasilAlamat({required this.label, required this.titik});

  /// Alamat lengkap yang siap ditampilkan.
  final String label;

  /// Koordinat hasil pencarian.
  final LatLng titik;
}

/// Alamat ringkas dari koordinat: nama kecamatan dan nama jalan.
class AlamatRingkas {
  const AlamatRingkas({required this.kecamatan, required this.jalan});

  /// Nama kecamatan, contoh "Denpasar Selatan".
  final String kecamatan;

  /// Nama jalan lengkap dengan nomor, contoh "Jalan Raya Sesetan No. 142".
  final String jalan;
}

/// Titik lokasi lengkap: koordinat dan alamatnya.
class TitikLokasi {
  const TitikLokasi({required this.titik, required this.alamat});

  final LatLng titik;
  final String alamat;
}

/// Alasan lokasi GPS tidak bisa dipakai.
enum GagalLokasi {
  /// Izin lokasi ditolak pengguna.
  izin,

  /// Layanan lokasi device dimatikan.
  layananMati,

  /// Tidak ada sinyal GPS yang bisa dikunci.
  gagal,
}
