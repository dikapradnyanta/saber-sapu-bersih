import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/screens/petugas/daftar_laporan_petugas_page.dart';
import 'package:saber/state/saber_state.dart';

class _StubReportRepository extends FakeSaberRepository {
  _StubReportRepository({required this.handler});

  final Future<List<Report>> Function() handler;

  @override
  Future<List<Report>> daftarLaporan() => handler();
}

void main() {
  Widget bungkus({required SaberRepository repo, required Widget anak}) =>
      ChangeNotifierProvider<SaberState>(
        create: (_) => SaberState(repo),
        child: SaberScope(
          repository: repo,
          child: MaterialApp(theme: buildSaberTheme(), home: anak),
        ),
      );

  testWidgets('Menampilkan loading state saat mengambil data', (
    WidgetTester tester,
  ) async {
    final Completer<List<Report>> completer = Completer<List<Report>>();
    final _StubReportRepository repo = _StubReportRepository(
      handler: () => completer.future,
    );

    await tester.pumpWidget(
      bungkus(repo: repo, anak: const DaftarLaporanPetugasPage()),
    );

    expect(find.text('Memuat daftar laporan...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const <Report>[]);
    await tester.pumpAndSettle();
  });

  testWidgets('Menampilkan empty state saat belum ada laporan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      bungkus(
        repo: FakeSaberRepository(),
        anak: const DaftarLaporanPetugasPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada laporan masuk'), findsOneWidget);
    expect(find.text('Muat Ulang'), findsOneWidget);
  });

  testWidgets(
    'Menampilkan semua laporan dari berbagai pelapor terurut terbaru',
    (WidgetTester tester) async {
      final _StubReportRepository repo = _StubReportRepository(
        handler: () async => <Report>[
          Report(
            id: 'laporan-0001',
            pelaporId: 'warga-1',
            lat: -8.67,
            lon: 115.21,
            keterangan: 'Laporan lebih lama',
            alamat: 'Jl. Lama',
            status: ReportStatus.dilaporkan,
            dibuatPada: DateTime(2026, 12, 10, 8, 0),
          ),
          Report(
            id: 'laporan-0002',
            pelaporId: 'warga-2',
            lat: -8.68,
            lon: 115.22,
            keterangan: 'Laporan paling baru',
            alamat: 'Jl. Baru',
            status: ReportStatus.diverifikasi,
            dibuatPada: DateTime(2026, 12, 12, 10, 0),
          ),
        ],
      );

      await tester.pumpWidget(
        bungkus(repo: repo, anak: const DaftarLaporanPetugasPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tugas Lapangan'), findsOneWidget);
      expect(find.text('Antrean Prioritas'), findsOneWidget);
      expect(find.text('Jl. Lama'), findsOneWidget);
      expect(find.text('Jl. Baru'), findsOneWidget);

      final double yBaru = tester.getTopLeft(find.text('Jl. Baru')).dy;
      final double yLama = tester.getTopLeft(find.text('Jl. Lama')).dy;
      expect(yBaru, lessThan(yLama));
    },
  );

  testWidgets('Menampilkan error state dan dapat mencoba ulang', (
    WidgetTester tester,
  ) async {
    int percobaan = 0;
    final _StubReportRepository repo = _StubReportRepository(
      handler: () async {
        percobaan++;
        if (percobaan == 1) {
          throw Exception('Koneksi terputus');
        }
        return <Report>[
          Report(
            id: 'laporan-0003',
            pelaporId: 'warga-3',
            lat: -8.69,
            lon: 115.23,
            keterangan: 'Sampah di pinggir sungai',
            alamat: 'Jl. Sungai',
            status: ReportStatus.dilaporkan,
            dibuatPada: DateTime(2026, 12, 12, 11, 0),
          ),
        ];
      },
    );

    await tester.pumpWidget(
      bungkus(repo: repo, anak: const DaftarLaporanPetugasPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tidak dapat memuat laporan'), findsOneWidget);
    expect(find.text('Coba Lagi'), findsOneWidget);

    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Jl. Sungai'), findsOneWidget);
  });
}
