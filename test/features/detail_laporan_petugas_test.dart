import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/screens/petugas/detail_laporan_petugas_page.dart';

class _FailingStatusRepository extends FakeSaberRepository {
  _FailingStatusRepository({required this.errorToThrow});

  final Exception errorToThrow;

  @override
  Future<Report> ubahStatus(
    String laporanId,
    ReportStatus status, {
    String? catatan,
  }) async {
    throw errorToThrow;
  }
}

void main() {
  Widget bungkus({required SaberRepository repo, required Widget anak}) =>
      SaberScope(
        repository: repo,
        child: MaterialApp(theme: buildSaberTheme(), home: anak),
      );

  testWidgets('Menampilkan detail aman saat foto dan keterangan kosong', (
    WidgetTester tester,
  ) async {
    final Report laporan = Report(
      id: 'laporan-0100',
      pelaporId: 'warga-1',
      lat: -8.6705,
      lon: 115.2126,
      keterangan: '',
      status: ReportStatus.dilaporkan,
      dibuatPada: DateTime(2026, 12, 11, 9, 0),
    );

    await tester.pumpWidget(
      bungkus(
        repo: FakeSaberRepository(),
        anak: DetailLaporanPetugasPage(laporan: laporan),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Foto belum tersedia'), findsOneWidget);
    expect(find.text('Tidak ada keterangan dari pelapor.'), findsOneWidget);
    expect(find.text('-8.67050, 115.21260'), findsOneWidget);
    expect(find.text('Saran AI belum tersedia'), findsOneWidget);
  });

  testWidgets('Warga tidak melihat tombol Verifikasi maupun Tolak', (
    WidgetTester tester,
  ) async {
    final Report laporan = Report(
      id: 'laporan-0101',
      pelaporId: 'warga-1',
      lat: -8.67,
      lon: 115.21,
      keterangan: 'Sampah di selokan',
      status: ReportStatus.dilaporkan,
      dibuatPada: DateTime(2026, 12, 11, 9, 0),
    );

    await tester.pumpWidget(
      bungkus(
        repo: FakeSaberRepository(),
        anak: DetailLaporanPetugasPage(
          laporan: laporan,
          peranPengguna: UserRole.warga,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Verifikasi'), findsNothing);
    expect(find.text('Tolak'), findsNothing);
    expect(find.text('Saran AI belum tersedia'), findsNothing);
    expect(find.text('Tidak ada saran AI'), findsNothing);
  });

  testWidgets('Petugas dapat memverifikasi laporan dan status langsung terbarui', (
    WidgetTester tester,
  ) async {
    final FakeSaberRepository repo = FakeSaberRepository(demo: true);
    final List<Report> semua = await repo.daftarLaporan();
    final Report target = semua.firstWhere(
      (Report r) => r.status == ReportStatus.dilaporkan,
    );
    Report? hasilCallback;

    await tester.pumpWidget(
      bungkus(
        repo: repo,
        anak: DetailLaporanPetugasPage(
          laporan: target,
          peranPengguna: UserRole.petugas,
          onStatusBerubah: (Report updated) => hasilCallback = updated,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();

    expect(find.text('Diverifikasi'), findsWidgets);
    expect(hasilCallback?.status, ReportStatus.diverifikasi);
  });

  testWidgets('Petugas menolak laporan melalui dialog alasan wajib', (
    WidgetTester tester,
  ) async {
    final FakeSaberRepository repo = FakeSaberRepository(demo: true);
    final List<Report> semua = await repo.daftarLaporan();
    final Report target = semua.firstWhere(
      (Report r) => r.status == ReportStatus.dilaporkan,
    );

    await tester.pumpWidget(
      bungkus(
        repo: repo,
        anak: DetailLaporanPetugasPage(
          laporan: target,
          peranPengguna: UserRole.petugas,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Tolak'));
    await tester.pumpAndSettle();

    expect(find.text('Tolak Laporan'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Tolak'));
    await tester.pumpAndSettle();
    expect(find.text('Alasan penolakan wajib diisi.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField),
      'Foto buram dan bukan sampah liar',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Tolak'));
    await tester.pumpAndSettle();

    expect(find.text('Ditolak'), findsWidgets);
    expect(find.text('Verifikasi'), findsNothing);
  });

  testWidgets('Menampilkan pesan Bahasa Indonesia saat server menolak transisi', (
    WidgetTester tester,
  ) async {
    final Report laporan = Report(
      id: 'laporan-0102',
      pelaporId: 'warga-1',
      lat: -8.67,
      lon: 115.21,
      keterangan: 'Sampah',
      status: ReportStatus.dilaporkan,
      dibuatPada: DateTime(2026, 12, 11, 9, 0),
    );
    final _FailingStatusRepository repo = _FailingStatusRepository(
      errorToThrow: const InvalidStatusTransitionException(
        dari: ReportStatus.dilaporkan,
        ke: ReportStatus.diangkut,
      ),
    );

    await tester.pumpWidget(
      bungkus(
        repo: repo,
        anak: DetailLaporanPetugasPage(laporan: laporan),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Perubahan status dari Dilaporkan ke Diangkut ditolak oleh sistem.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'Petugas dapat mengubah status berurutan sampai Selesai tanpa loncat',
    (WidgetTester tester) async {
      final FakeSaberRepository repo = FakeSaberRepository(demo: true);
      final List<Report> semua = await repo.daftarLaporan();
      final Report target = semua.firstWhere(
        (Report r) => r.status == ReportStatus.dilaporkan,
      );

      await tester.pumpWidget(
        bungkus(
          repo: repo,
          anak: DetailLaporanPetugasPage(
            laporan: target,
            peranPengguna: UserRole.petugas,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Dari Dilaporkan hanya boleh Verifikasi / Tolak (bukan Tandai Diangkut).
      expect(find.text('Verifikasi'), findsOneWidget);
      expect(find.text('Tandai Diangkut'), findsNothing);
      expect(find.text('Tandai Selesai'), findsNothing);

      await tester.tap(find.text('Verifikasi'));
      await tester.pumpAndSettle();

      expect(find.text('Tandai Diangkut'), findsOneWidget);
      expect(find.text('Tandai Selesai'), findsNothing);

      await tester.tap(find.text('Tandai Diangkut'));
      await tester.pumpAndSettle();

      expect(find.text('Tandai Selesai'), findsOneWidget);

      await tester.tap(find.text('Tandai Selesai'));
      await tester.pumpAndSettle();

      // Status akhir: tidak ada lagi tombol aksi.
      expect(find.text('Verifikasi'), findsNothing);
      expect(find.text('Tandai Diangkut'), findsNothing);
      expect(find.text('Tandai Selesai'), findsNothing);
      expect(find.text('Tolak'), findsNothing);
    },
  );
}
