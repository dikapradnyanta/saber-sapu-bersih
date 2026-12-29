import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/screens/petugas/peta_laporan_petugas_page.dart';

class _StubMapRepository extends FakeSaberRepository {
  _StubMapRepository({required this.handler});

  final Future<List<Report>> Function() handler;

  @override
  Future<List<Report>> daftarLaporan() => handler();
}

void main() {
  Widget bungkus({required SaberRepository repo, required Widget anak}) =>
      SaberScope(
        repository: repo,
        child: MaterialApp(theme: buildSaberTheme(), home: anak),
      );

  testWidgets('Menampilkan loading state saat mengambil data peta', (
    WidgetTester tester,
  ) async {
    final Completer<List<Report>> completer = Completer<List<Report>>();
    final _StubMapRepository repo = _StubMapRepository(
      handler: () => completer.future,
    );

    await tester.pumpWidget(
      bungkus(repo: repo, anak: const PetaLaporanPetugasPage()),
    );

    expect(find.text('Memuat peta laporan...'), findsOneWidget);
    completer.complete(const <Report>[]);
    await tester.pumpAndSettle();
  });

  testWidgets('Menampilkan empty state saat tidak ada titik valid', (
    WidgetTester tester,
  ) async {
    final _StubMapRepository repo = _StubMapRepository(
      handler: () async => <Report>[
        Report(
          id: 'laporan-0001',
          pelaporId: 'warga-1',
          lat: double.nan,
          lon: double.nan,
          keterangan: 'Lokasi tidak valid',
          status: ReportStatus.dilaporkan,
          dibuatPada: DateTime(2026, 12, 11, 8, 0),
        ),
        Report(
          id: 'laporan-0002',
          pelaporId: 'warga-2',
          lat: 0,
          lon: 0,
          keterangan: 'Lokasi nol',
          status: ReportStatus.dilaporkan,
          dibuatPada: DateTime(2026, 12, 11, 9, 0),
        ),
      ],
    );

    await tester.pumpWidget(
      bungkus(repo: repo, anak: const PetaLaporanPetugasPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada titik laporan'), findsOneWidget);
  });

  testWidgets('Menampilkan marker laporan valid, atribusi OSM, dan tap marker', (
    WidgetTester tester,
  ) async {
    final _StubMapRepository repo = _StubMapRepository(
      handler: () async => <Report>[
        Report(
          id: 'laporan-0010',
          pelaporId: 'warga-1',
          lat: -8.6705,
          lon: 115.2126,
          keterangan: 'Tumpukan sampah plastik',
          alamat: 'Jl. Puputan',
          status: ReportStatus.dilaporkan,
          dibuatPada: DateTime(2026, 12, 10, 8, 0),
        ),
        Report(
          id: 'laporan-0011',
          pelaporId: 'warga-2',
          lat: double.nan,
          lon: 115.21,
          keterangan: 'Koordinat rusak harus dilewati',
          status: ReportStatus.diverifikasi,
          dibuatPada: DateTime(2026, 12, 11, 8, 0),
        ),
      ],
    );

    Report? laporanDipilih;
    await tester.pumpWidget(
      bungkus(
        repo: repo,
        anak: PetaLaporanPetugasPage(
          sekarang: () => DateTime(2026, 12, 12, 10, 0),
          onTapLaporan: (Report r) => laporanDipilih = r,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 titik di peta'), findsOneWidget);
    expect(find.byType(FlutterMap), findsOneWidget);
    expect(find.textContaining('OpenStreetMap contributors'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.warning_amber_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Proses'), findsOneWidget);
    await tester.tap(find.text('Proses'));
    await tester.pumpAndSettle();

    expect(laporanDipilih?.id, 'laporan-0010');
  });

  testWidgets('Menampilkan error state dan tombol Coba Lagi', (
    WidgetTester tester,
  ) async {
    int percobaan = 0;
    final _StubMapRepository repo = _StubMapRepository(
      handler: () async {
        percobaan++;
        if (percobaan == 1) {
          throw Exception('Server gagal');
        }
        return const <Report>[];
      },
    );

    await tester.pumpWidget(
      bungkus(repo: repo, anak: const PetaLaporanPetugasPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Peta tidak dapat dimuat'), findsOneWidget);
    await tester.tap(find.text('Coba Lagi'));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada titik laporan'), findsOneWidget);
  });
}
