import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/screens/app_shell_page.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/screens/warga/petugas/notifikasi_page.dart';
import 'package:saber/screens/warga/petugas/pengajuan_petugas_page.dart';
import 'package:saber/screens/warga/petugas/status_verifikasi_page.dart';
import 'package:saber/state/saber_state.dart';
void main() {
  final DateTime now = DateTime(2026, 12, 11, 9);

  FakeSaberRepository build({bool demo = false}) => FakeSaberRepository(
    demo: demo,
    clock: () => now,
  );

  /// Repo dengan sesi warga aktif, supaya layar tahu data milik siapa.
  Future<FakeSaberRepository> buildMasuk({
    bool demo = false,
    bool jamAsli = false,
  }) async {
    final FakeSaberRepository repo = FakeSaberRepository(
      demo: demo,
      clock: jamAsli ? DateTime.now : () => now,
    );
    await repo.masuk(email: 'warga@saber.id', sandi: 'apapun');
    return repo;
  }

  Widget bungkus({required FakeSaberRepository repo, required Widget anak}) => SaberScope(
    repository: repo,
    child: MaterialApp(theme: buildSaberTheme(), home: anak),
  );

  group('pengajuan petugas', () {
    test('pengajuan baru berstatus menunggu', () async {
      final FakeSaberRepository repo = build();

      await repo.ajukanPetugas(
        userId: 'warga-1',
        namaLengkap: 'Putu Ayu',
        instansi: 'Dinas Kebersihan',
        noHp: '081234567890',
        noIdentitas: '1234567890',
        alasan: 'Petugas lapangan',
      );

      final PetugasApplication? pengajuan = await repo.pengajuanPetugas('warga-1');
      expect(pengajuan, isNotNull);
      expect(pengajuan!.status, PengajuanStatus.menunggu);
      expect(pengajuan.instansi, 'Dinas Kebersihan');
      expect(await repo.pengajuanPetugas('warga-2'), isNull);
    });

    test('kode undangan dipakai sekali saja', () async {
      final FakeSaberRepository repo = build(demo: true);

      expect(await repo.pakaiKodeUndangan(kode: 'SB2026', userId: 'warga-1'), isTrue);
      expect(await repo.pakaiKodeUndangan(kode: 'SB2026', userId: 'warga-2'), isFalse);
      expect(await repo.pakaiKodeUndangan(kode: 'SB2025', userId: 'warga-1'), isFalse);
      expect(await repo.pakaiKodeUndangan(kode: 'SALAH', userId: 'warga-1'), isFalse);
    });

    test('notifikasi memuat status pengajuan', () async {
      final FakeSaberRepository repo = build(demo: true);

      final List<Notifikasi> daftar = await repo.daftarNotifikasi('warga-1');

      expect(daftar, isNotEmpty);
      expect(
        daftar.any((Notifikasi n) => n.judul.contains('Pengajuan')),
        isTrue,
      );
    });

    test('tandai dibaca menandai semua notifikasi', () async {
      final FakeSaberRepository repo = build(demo: true);

      await repo.tandaiNotifikasiDibaca('warga-1');

      final List<Notifikasi> daftar = await repo.daftarNotifikasi('warga-1');
      expect(daftar.where((Notifikasi n) => !n.dibaca), isEmpty);
    });
  });

  group('layar petugas', () {
    testWidgets('formulir menolak isian kosong', (WidgetTester tester) async {
      await tester.pumpWidget(
        bungkus(repo: build(), anak: const AktivasiPetugasPage(tabAwal: AktivasiTab.formulir)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Ajukan sebagai petugas'));
      await tester.pump();

      expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
    });

    testWidgets('tab kode undangan menampilkan input kode',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        bungkus(repo: build(), anak: const AktivasiPetugasPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Masukkan kode undangan'), findsOneWidget);
      expect(find.text('Gunakan kode undangan'), findsOneWidget);
    });

    testWidgets('kode undangan sah mengaktifkan peran petugas dan buka rute petugas',
        (WidgetTester tester) async {
      final FakeSaberRepository repo = await buildMasuk(demo: true);
      await tester.pumpWidget(
        SaberScope(
          repository: repo,
          child: MaterialApp(
            theme: buildSaberTheme(),
            home: const AktivasiPetugasPage(),
            routes: {
              SaberRoutes.petugas: (_) => const Scaffold(body: Text('Layar Petugas')),
              SaberRoutes.login: (_) => const Scaffold(body: Text('Layar Login')),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'SB2026');
      await tester.tap(find.text('Gunakan kode undangan'));
      await tester.pumpAndSettle();

      expect(repo.penggunaSaatIni?.role, UserRole.petugas);
      expect(find.text('Layar Petugas'), findsOneWidget);
    });

    testWidgets('pakai kode sebelum login diarahkan ke layar login',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        SaberScope(
          repository: build(demo: true),
          child: MaterialApp(
            theme: buildSaberTheme(),
            home: const AktivasiPetugasPage(),
            routes: {
              SaberRoutes.login: (_) => const Scaffold(body: Text('Layar Login')),
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'SB2026');
      await tester.tap(find.text('Gunakan kode undangan'));
      await tester.pumpAndSettle();

      expect(find.text('Layar Login'), findsOneWidget);
    });

    testWidgets('status menunggu tampil di layar verifikasi',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        bungkus(repo: await buildMasuk(demo: true), anak: const StatusVerifikasiPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengajuan sedang diverifikasi'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Pemeriksaan oleh Admin DLHK'),
        200,
      );
      expect(find.text('Pemeriksaan oleh Admin DLHK'), findsOneWidget);
      expect(find.text('Lanjut ke Beranda Warga'), findsOneWidget);
    });

    testWidgets('notifikasi menampilkan daftar', (WidgetTester tester) async {
      // Pengelompokan memakai jam asli, jadi repo juga memakai jam asli.
      await tester.pumpWidget(
        bungkus(
          repo: await buildMasuk(demo: true, jamAsli: true),
          anak: const NotifikasiPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Laporan #SBR-0479 selesai'), findsOneWidget);
      expect(find.text('Hari ini'), findsOneWidget);
    });

    testWidgets('tandai dibaca tidak melempar error', (WidgetTester tester) async {
      await tester.pumpWidget(
        bungkus(
          repo: await buildMasuk(demo: true, jamAsli: true),
          anak: const NotifikasiPage(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tandai dibaca'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('0 belum dibaca'), findsOneWidget);
    });

    testWidgets('AppShellPage adaptif menampilkan tab petugas dan akses profil',
        (WidgetTester tester) async {
      final FakeSaberRepository repo = FakeSaberRepository(demo: true);
      await repo.masuk(email: 'petugas@saber.id', sandi: 'apapun');

      await tester.pumpWidget(
        ChangeNotifierProvider<SaberState>(
          create: (_) => SaberState(repo),
          child: SaberScope(
            repository: repo,
            child: MaterialApp(
              theme: buildSaberTheme(),
              home: const AppShellPage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tugas'), findsOneWidget);
      expect(find.text('Peta'), findsOneWidget);
      expect(find.text('Riwayat'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      expect(find.text('Peringkat'), findsNothing);

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Tugas'), findsOneWidget);

      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      expect(find.text('Profil Petugas'), findsOneWidget);
      expect(find.text('Ganti Peran ke Petugas'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('Keluar dari Akun'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Keluar dari Akun'), findsOneWidget);
    });
  });
}
