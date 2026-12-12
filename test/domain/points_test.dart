import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/points.dart';
import 'package:saber/domain/report_status.dart';

void main() {
  group('pointsForTransition', () {
    test('menjadi Selesai menambah 10 poin', () {
      expect(
        pointsForTransition(ReportStatus.diangkut, ReportStatus.selesai),
        poinPerLaporanSelesai,
      );
    });

    test('transisi lain tidak menambah poin', () {
      expect(pointsForTransition(ReportStatus.dilaporkan, ReportStatus.diverifikasi), 0);
      expect(pointsForTransition(ReportStatus.diverifikasi, ReportStatus.diangkut), 0);
      expect(pointsForTransition(ReportStatus.dilaporkan, ReportStatus.ditolak), 0);
    });

    test('poin tidak bertambah dua kali', () {
      // Selesai adalah status akhir, jadi tidak ada transisi lanjutan.
      expect(canTransition(ReportStatus.selesai, ReportStatus.selesai), isFalse);
      expect(pointsForTransition(ReportStatus.selesai, ReportStatus.selesai), 0);
    });
  });
}
