import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saber/services/local/penyimpanan_lokal.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/report_status.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  group('PenyimpananLokal', () {
    test('laporan yang disimpan masih ada setelah dibaca lagi', () async {
      const PenyimpananLokal simpan = PenyimpananLokal();
      final Report laporan = Report(
        id: 'laporan-1',
        pelaporId: 'warga-1',
        lat: -8.67,
        lon: 115.21,
        keterangan: 'Tumpukan kardus',
        status: ReportStatus.dilaporkan,
        dibuatPada: DateTime(2026, 12, 10, 9),
      );

      await simpan.simpanLaporan(<Report>[laporan]);
      final List<Report> kembali = await simpan.bacaLaporan();

      expect(kembali, hasLength(1));
      expect(kembali.first.id, 'laporan-1');
      expect(kembali.first.keterangan, 'Tumpukan kardus');
      expect(kembali.first.status, ReportStatus.dilaporkan);
    });

    test('belum ada data berarti daftar kosong', () async {
      const PenyimpananLokal simpan = PenyimpananLokal();

      expect(await simpan.bacaLaporan(), isEmpty);
    });

    test('data rusak dibaca sebagai daftar kosong', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PenyimpananLokal.kunciLaporan: 'bukan json',
      });
      const PenyimpananLokal simpan = PenyimpananLokal();

      expect(await simpan.bacaLaporan(), isEmpty);
    });

    test('hapus satu laporan tidak mengubah laporan lain', () async {
      const PenyimpananLokal simpan = PenyimpananLokal();
      Report buat(String id) => Report(
            id: id,
            pelaporId: 'warga-1',
            lat: -8.67,
            lon: 115.21,
            keterangan: 'Sampah di $id',
            status: ReportStatus.dilaporkan,
            dibuatPada: DateTime(2026, 12, 10, 9),
          );

      await simpan.simpanLaporan(<Report>[buat('laporan-1'), buat('laporan-2')]);
      await simpan.hapusLaporan('laporan-1');

      final List<Report> tersisa = await simpan.bacaLaporan();
      expect(tersisa, hasLength(1));
      expect(tersisa.first.id, 'laporan-2');
    });
  });
}
