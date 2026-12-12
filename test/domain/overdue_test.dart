import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/overdue.dart';
import 'package:saber/domain/report_status.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 10, 12);

  group('isOverdue', () {
    test('tepat 48 jam sudah terlambat', () {
      expect(
        isOverdue(
          dibuatPada: now.subtract(const Duration(hours: 48)),
          now: now,
          status: ReportStatus.dilaporkan,
        ),
        isTrue,
      );
    });

    test('47 jam 59 menit belum terlambat', () {
      expect(
        isOverdue(
          dibuatPada: now.subtract(const Duration(hours: 47, minutes: 59)),
          now: now,
          status: ReportStatus.dilaporkan,
        ),
        isFalse,
      );
    });

    test('status akhir tidak pernah terlambat', () {
      expect(
        isOverdue(
          dibuatPada: now.subtract(const Duration(days: 10)),
          now: now,
          status: ReportStatus.selesai,
        ),
        isFalse,
      );
      expect(
        isOverdue(
          dibuatPada: now.subtract(const Duration(days: 10)),
          now: now,
          status: ReportStatus.ditolak,
        ),
        isFalse,
      );
    });

    test('laporan yang masih aktif lewat 48 jam terlambat', () {
      expect(
        isOverdue(
          dibuatPada: now.subtract(const Duration(hours: 49)),
          now: now,
          status: ReportStatus.diangkut,
        ),
        isTrue,
      );
    });

    test('perbandingan konsisten lintas zona waktu (UTC vs lokal)', () {
      final DateTime dibuatUtc = DateTime.utc(2026, 12, 10, 4, 0);
      final DateTime tepat48JamUtc = DateTime.utc(2026, 12, 12, 4, 0);
      final DateTime kurangSatuMenitUtc = DateTime.utc(2026, 12, 12, 3, 59);

      expect(
        isOverdue(
          dibuatPada: dibuatUtc.toLocal(),
          now: tepat48JamUtc,
          status: ReportStatus.dilaporkan,
        ),
        isTrue,
      );
      expect(
        isOverdue(
          dibuatPada: dibuatUtc.toLocal(),
          now: kurangSatuMenitUtc,
          status: ReportStatus.dilaporkan,
        ),
        isFalse,
      );
    });
  });
}
