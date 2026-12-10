import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/duplicate.dart';

/// Menggeser lintang sejauh [meter] meter ke utara.
double _offsetLat(double lat, double meter) =>
    lat + meter / 111194.9; // satu derajat lintang = 111194.9 meter

void main() {
  final DateTime now = DateTime(2026, 12, 10, 12);
  const double lat = -8.65;
  const double lon = 115.22;

  group('findDuplicate', () {
    test('laporan 33 meter dan 2 jam dianggap duplikat', () {
      final LokasiLaporan lama = LokasiLaporan(
        lat: lat,
        lon: lon,
        dibuatPada: now.subtract(const Duration(hours: 2)),
      );

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(
          lat: _offsetLat(lat, 33),
          lon: lon,
          dibuatPada: now,
        ),
        existing: [lama],
        now: now,
      );

      expect(cocok, isNotNull);
      expect(cocok!.distanceMeters, closeTo(33, 1));
    });

    test('laporan 111 meter bukan duplikat', () {
      final LokasiLaporan lama = LokasiLaporan(
        lat: lat,
        lon: lon,
        dibuatPada: now.subtract(const Duration(hours: 2)),
      );

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(
          lat: _offsetLat(lat, 111),
          lon: lon,
          dibuatPada: now,
        ),
        existing: [lama],
        now: now,
      );

      expect(cocok, isNull);
    });

    test('laporan di luar jendela 24 jam bukan duplikat', () {
      final LokasiLaporan lama = LokasiLaporan(
        lat: lat,
        lon: lon,
        dibuatPada: now.subtract(const Duration(hours: 25)),
      );

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(
          lat: _offsetLat(lat, 33),
          lon: lon,
          dibuatPada: now,
        ),
        existing: [lama],
        now: now,
      );

      expect(cocok, isNull);
    });

    test('jarak 49 meter masih duplikat', () {
      final LokasiLaporan lama = LokasiLaporan(
        lat: lat,
        lon: lon,
        dibuatPada: now.subtract(const Duration(hours: 1)),
      );

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(
          lat: _offsetLat(lat, 49),
          lon: lon,
          dibuatPada: now,
        ),
        existing: [lama],
        now: now,
      );

      expect(cocok, isNotNull);
    });

    test('jarak 51 meter bukan duplikat', () {
      final LokasiLaporan lama = LokasiLaporan(
        lat: lat,
        lon: lon,
        dibuatPada: now.subtract(const Duration(hours: 1)),
      );

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(
          lat: _offsetLat(lat, 51),
          lon: lon,
          dibuatPada: now,
        ),
        existing: [lama],
        now: now,
      );

      expect(cocok, isNull);
    });

    test('tidak ada laporan berarti tidak ada duplikat', () {
      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(lat: lat, lon: lon, dibuatPada: now),
        existing: const [],
        now: now,
      );

      expect(cocok, isNull);
    });

    test('laporan paling dekat yang dipilih', () {
      final LokasiLaporan jauh = LokasiLaporan(
        lat: _offsetLat(lat, 45),
        lon: lon,
        dibuatPada: now.subtract(const Duration(hours: 1)),
      );
      final LokasiLaporan dekat = LokasiLaporan(
        lat: _offsetLat(lat, 10),
        lon: lon,
        dibuatPada: now.subtract(const Duration(hours: 3)),
      );

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(lat: lat, lon: lon, dibuatPada: now),
        existing: [jauh, dekat],
        now: now,
      );

      expect(cocok!.distanceMeters, closeTo(10, 1));
    });
  });
}
