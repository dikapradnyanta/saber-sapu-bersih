import 'package:flutter_test/flutter_test.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/domain/report_status.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 10, 12);

  FakeSaberRepository build({bool demo = false}) => FakeSaberRepository(
    demo: demo,
    clock: () => now,
  );

  group('FakeSaberRepository', () {
    test('tanpa mode demo keadaan kosong', () async {
      final FakeSaberRepository repo = build();

      expect(await repo.daftarLaporan(), isEmpty);
      expect(await repo.daftarProfil(), isEmpty);
    });

    test('kirim laporan tersimpan dengan status Dilaporkan', () async {
      final FakeSaberRepository repo = build();

      final Report laporan = await repo.kirimLaporan(
        pelaporId: 'warga-1',
        lat: -8.65,
        lon: 115.22,
        keterangan: 'Sampah di sungai',
      );

      expect(laporan.status, ReportStatus.dilaporkan);
      expect((await repo.daftarLaporan()).length, 1);
      expect((await repo.laporanSaya('warga-1')).length, 1);
    });

    test('laporan terlalu dekat ditolak sebagai duplikat', () async {
      final FakeSaberRepository repo = build();
      await repo.kirimLaporan(
        pelaporId: 'warga-1',
        lat: -8.65,
        lon: 115.22,
        keterangan: 'Sampah di sungai',
      );

      expect(
        () => repo.kirimLaporan(
          pelaporId: 'warga-2',
          lat: -8.6497, // sekitar 33 meter dari laporan pertama
          lon: 115.22,
          keterangan: 'Sampah di sungai lagi',
        ),
        throwsA(isA<DuplicateReportException>()),
      );
    });

    test('loncat status ditolak', () async {
      final FakeSaberRepository repo = build();
      final Report laporan = await repo.kirimLaporan(
        pelaporId: 'warga-1',
        lat: -8.65,
        lon: 115.22,
        keterangan: 'Sampah di sungai',
      );

      expect(
        () => repo.ubahStatus(laporan.id, ReportStatus.diangkut),
        throwsA(isA<InvalidStatusTransitionException>()),
      );
    });

    test('status Selesai menambah 10 poin sekali', () async {
      final FakeSaberRepository repo = build(demo: true);
      final List<Report> laporan = await repo.daftarLaporan();
      final Report aktif = laporan.firstWhere(
        (Report r) => r.status == ReportStatus.dilaporkan,
      );

      await repo.ubahStatus(aktif.id, ReportStatus.diverifikasi);
      await repo.ubahStatus(aktif.id, ReportStatus.diangkut);
      final Report selesai = await repo.ubahStatus(
        aktif.id,
        ReportStatus.selesai,
      );

      expect(selesai.status, ReportStatus.selesai);
      expect(selesai.selesaiPada, isNotNull);
      // Poin awal `warga-1` di mode demo adalah 120, lalu +10 saat selesai.
      expect((await repo.profil('warga-1'))!.poin, 130);
      expect((await repo.statusLog(aktif.id)).length, 3);
    });
  });
}
