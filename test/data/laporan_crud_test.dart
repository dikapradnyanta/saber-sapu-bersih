import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/services/local/penyimpanan_lokal.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  final DateTime now = DateTime(2026, 12, 10, 12);

  FakeSaberRepository build({PenyimpananLokal? penyimpanan}) =>
      FakeSaberRepository(
        clock: () => now,
        penyimpanan: penyimpanan ?? const PenyimpananLokal(),
      );

  group('CRUD laporan', () {
    test('tambah, lihat, ubah, lalu hapus laporan', () async {
      final FakeSaberRepository repo = build();

      // Tambah.
      final Report laporan = await repo.kirimLaporan(
        pelaporId: 'warga-1',
        lat: -8.65,
        lon: 115.22,
        keterangan: 'Sampah di sungai',
      );
      expect(laporan.status, ReportStatus.dilaporkan);

      // Lihat.
      expect(await repo.laporanSaya('warga-1'), hasLength(1));

      // Ubah.
      final Report diubah = await repo.ubahStatus(
        laporan.id,
        ReportStatus.diverifikasi,
      );
      expect(diubah.status, ReportStatus.diverifikasi);

      // Hapus.
      await repo.hapusLaporan(laporan.id);
      expect(await repo.daftarLaporan(), isEmpty);
      expect(await repo.laporanSaya('warga-1'), isEmpty);
    });

    test('laporan tetap ada setelah aplikasi dibuka lagi', () async {
      final FakeSaberRepository pertama = build();
      final Report laporan = await pertama.kirimLaporan(
        pelaporId: 'warga-1',
        lat: -8.65,
        lon: 115.22,
        keterangan: 'Sampah di sungai',
      );

      // Aplikasi ditutup lalu dibuka lagi: repository baru membaca data lama.
      final FakeSaberRepository kedua = build();
      await kedua.pulihkanDataLokal();

      final List<Report> tersimpan = await kedua.laporanSaya('warga-1');
      expect(tersimpan, hasLength(1));
      expect(tersimpan.first.id, laporan.id);
      expect(tersimpan.first.keterangan, 'Sampah di sungai');
    });

    test('laporan yang dihapus tidak muncul lagi setelah dibuka lagi', () async {
      final FakeSaberRepository pertama = build();
      final Report laporan = await pertama.kirimLaporan(
        pelaporId: 'warga-1',
        lat: -8.65,
        lon: 115.22,
        keterangan: 'Sampah di sungai',
      );
      await pertama.hapusLaporan(laporan.id);

      final FakeSaberRepository kedua = build();
      await kedua.pulihkanDataLokal();

      expect(await kedua.daftarLaporan(), isEmpty);
    });
  });
}
