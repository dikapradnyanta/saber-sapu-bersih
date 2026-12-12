import 'geo.dart';

/// Lokasi dan waktu dibuatnya sebuah laporan, dipakai untuk cek duplikat.
class LokasiLaporan {
  const LokasiLaporan({required this.lat, required this.lon, required this.dibuatPada});

  final double lat;
  final double lon;
  final DateTime dibuatPada;
}

/// Laporan lama yang cocok dengan laporan baru.
class DuplicateMatch {
  const DuplicateMatch({required this.lokasi, required this.distanceMeters});

  final LokasiLaporan lokasi;
  final double distanceMeters;
}

/// Jendela waktu dua laporan dianggap duplikat.
const Duration jendelaDuplikat = Duration(hours: 24);

/// Jarak maksimum dua laporan dianggap duplikat.
const double radiusDuplikatMeter = 50;

/// Mencari laporan yang dianggap duplikat dari laporan baru [calon].
///
/// Duplikat kalau jaraknya tidak lebih dari [radiusMeter] dan laporan lama
/// dibuat dalam [jendela] terakhir. Laporan Ditolak dan Selesai ikut dihitung,
/// mengikuti bunyi aturan.
DuplicateMatch? findDuplicate({
  required LokasiLaporan calon,
  required Iterable<LokasiLaporan> existing,
  required DateTime now,
  Duration jendela = jendelaDuplikat,
  double radiusMeter = radiusDuplikatMeter,
}) {
  DuplicateMatch? terbaik;

  for (final LokasiLaporan lama in existing) {
    if (now.difference(lama.dibuatPada) > jendela) continue;

    final double jarak = haversineDistanceMeters(
      lat1: calon.lat,
      lon1: calon.lon,
      lat2: lama.lat,
      lon2: lama.lon,
    );
    if (jarak > radiusMeter) continue;

    if (terbaik == null || jarak < terbaik.distanceMeters) {
      terbaik = DuplicateMatch(lokasi: lama, distanceMeters: jarak);
    }
  }

  return terbaik;
}
