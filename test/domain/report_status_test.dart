import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/report_status.dart';

void main() {
  group('canTransition', () {
    test('Dilaporkan ke Diangkut ditolak', () {
      expect(canTransition(ReportStatus.dilaporkan, ReportStatus.diangkut), isFalse);
    });

    test('urutan normal diizinkan', () {
      expect(canTransition(ReportStatus.dilaporkan, ReportStatus.diverifikasi), isTrue);
      expect(canTransition(ReportStatus.diverifikasi, ReportStatus.diangkut), isTrue);
      expect(canTransition(ReportStatus.diangkut, ReportStatus.selesai), isTrue);
    });

    test('Ditolak boleh dari tahap aktif mana pun', () {
      expect(canTransition(ReportStatus.dilaporkan, ReportStatus.ditolak), isTrue);
      expect(canTransition(ReportStatus.diverifikasi, ReportStatus.ditolak), isTrue);
      expect(canTransition(ReportStatus.diangkut, ReportStatus.ditolak), isTrue);
    });

    test('status akhir tidak bisa berubah', () {
      expect(canTransition(ReportStatus.selesai, ReportStatus.dilaporkan), isFalse);
      expect(canTransition(ReportStatus.ditolak, ReportStatus.diverifikasi), isFalse);
      expect(isTerminalStatus(ReportStatus.selesai), isTrue);
      expect(isTerminalStatus(ReportStatus.ditolak), isTrue);
      expect(isTerminalStatus(ReportStatus.diangkut), isFalse);
    });

    test('kembali ke status sebelumnya ditolak', () {
      expect(canTransition(ReportStatus.diangkut, ReportStatus.diverifikasi), isFalse);
      expect(canTransition(ReportStatus.selesai, ReportStatus.selesai), isFalse);
    });
  });

  group('nextStatuses', () {
    test('mengembalikan daftar status tujuan yang valid saja', () {
      expect(
        nextStatuses(ReportStatus.dilaporkan),
        {ReportStatus.diverifikasi, ReportStatus.ditolak},
      );
      expect(
        nextStatuses(ReportStatus.diverifikasi),
        {ReportStatus.diangkut, ReportStatus.ditolak},
      );
      expect(
        nextStatuses(ReportStatus.diangkut),
        {ReportStatus.selesai, ReportStatus.ditolak},
      );
      expect(nextStatuses(ReportStatus.selesai), isEmpty);
      expect(nextStatuses(ReportStatus.ditolak), isEmpty);
    });
  });
}
