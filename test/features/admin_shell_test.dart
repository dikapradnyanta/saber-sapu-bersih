import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/screens/admin/admin_shell_page.dart';

void main() {
  Widget bungkus({required FakeSaberRepository repo, required Widget anak}) =>
      SaberScope(
        repository: repo,
        child: MaterialApp(theme: buildSaberTheme(), home: anak),
      );

  testWidgets('Panel admin menampilkan sidebar dan KPI dashboard', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeSaberRepository repo = FakeSaberRepository(demo: true);
    await repo.masuk(email: 'admin@saber.id', sandi: 'apapun');

    await tester.pumpWidget(bungkus(repo: repo, anak: const AdminHomePage()));
    await tester.pumpAndSettle();

    expect(find.text('Ringkasan'), findsOneWidget);
    expect(find.text('Laporan Masuk'), findsOneWidget);
    expect(find.text('Pengajuan Petugas'), findsWidgets);
    expect(find.text('Kode Undangan'), findsOneWidget);
    expect(find.text('Analitik Wilayah'), findsOneWidget);
    expect(find.text('UMUM'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Bantuan'), findsOneWidget);
    expect(find.text('Total Laporan'), findsOneWidget);
    expect(find.text('Laporan Tuntas'), findsOneWidget);
    expect(find.text('Sedang Diangkut'), findsOneWidget);
    expect(find.text('Terlambat (>48j)'), findsOneWidget);
  });

  testWidgets('Menu sidebar membuka halaman Laporan Masuk', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeSaberRepository repo = FakeSaberRepository(demo: true);
    await repo.masuk(email: 'admin@saber.id', sandi: 'apapun');

    await tester.pumpWidget(bungkus(repo: repo, anak: const AdminHomePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Laporan Masuk'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Pilih laporan di sebelah kiri'), findsOneWidget);
    expect(find.textContaining('Perlu Tindakan'), findsOneWidget);
  });

  testWidgets('Tombol Buat Kode di dashboard membuka halaman Kode Undangan', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final FakeSaberRepository repo = FakeSaberRepository(demo: true);
    await repo.masuk(email: 'admin@saber.id', sandi: 'apapun');

    await tester.pumpWidget(bungkus(repo: repo, anak: const AdminHomePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Buat Kode'));
    await tester.pumpAndSettle();

    expect(find.text('Generator Kode'), findsOneWidget);
    expect(find.text('Daftar Kode Undangan'), findsOneWidget);
  });
}
