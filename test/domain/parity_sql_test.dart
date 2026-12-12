import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/duplicate.dart';
import 'package:saber/domain/geo.dart';
import 'package:saber/domain/overdue.dart';
import 'package:saber/domain/report_status.dart';

double _bulat1Desimal(double nilai) => (nilai * 10).round() / 10;

void main() {
  group('Paritas Dart vs SQL (T43 / 007_tes.sql)', () {
    test('contoh 1: (-40.0, -140.0) vs (-40.0003, -140.0) = 33.4 m, 2 jam -> duplikat', () {
      final DateTime now = DateTime.utc(2026, 12, 12, 12, 0);
      final double jarak = haversineDistanceMeters(
        lat1: -40.0,
        lon1: -140.0,
        lat2: -40.0003,
        lon2: -140.0,
      );

      expect(_bulat1Desimal(jarak), 33.4);

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(lat: -40.0003, lon: -140.0, dibuatPada: now),
        existing: [
          LokasiLaporan(
            lat: -40.0,
            lon: -140.0,
            dibuatPada: now.subtract(const Duration(hours: 2)),
          ),
        ],
        now: now,
      );

      expect(cocok, isNotNull);
      expect(_bulat1Desimal(cocok!.distanceMeters), 33.4);
    });

    test('contoh 2: (-40.0, -140.0) vs (-40.001, -140.0) = 111.2 m -> bukan duplikat', () {
      final DateTime now = DateTime.utc(2026, 12, 12, 12, 0);
      final double jarak = haversineDistanceMeters(
        lat1: -40.0,
        lon1: -140.0,
        lat2: -40.001,
        lon2: -140.0,
      );

      expect(_bulat1Desimal(jarak), 111.2);

      final DuplicateMatch? cocok = findDuplicate(
        calon: LokasiLaporan(lat: -40.001, lon: -140.0, dibuatPada: now),
        existing: [
          LokasiLaporan(
            lat: -40.0,
            lon: -140.0,
            dibuatPada: now.subtract(const Duration(hours: 2)),
          ),
        ],
        now: now,
      );

      expect(cocok, isNull);
    });

    test('contoh 3: Terlambat 48 jam, 47j59m belum, Ditolak dan Selesai tidak terlambat', () {
      final DateTime dibuat = DateTime.utc(2026, 12, 10, 0, 0);
      final DateTime tepat48Jam = DateTime.utc(2026, 12, 12, 0, 0);
      final DateTime kurang1Menit = DateTime.utc(2026, 12, 11, 23, 59);

      expect(
        isOverdue(dibuatPada: dibuat, now: tepat48Jam, status: ReportStatus.dilaporkan),
        isTrue,
      );
      expect(
        isOverdue(dibuatPada: dibuat, now: kurang1Menit, status: ReportStatus.dilaporkan),
        isFalse,
      );
      expect(
        isOverdue(dibuatPada: dibuat, now: tepat48Jam, status: ReportStatus.ditolak),
        isFalse,
      );
      expect(
        isOverdue(dibuatPada: dibuat, now: tepat48Jam, status: ReportStatus.selesai),
        isFalse,
      );
    });
  });
}
