import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/data/fake/fake_saber_repository.dart';
import 'package:saber/data/models.dart';
import 'package:saber/data/repository_scope.dart';
import 'package:saber/features/warga/petugas/notifikasi_page.dart';
import 'package:saber/features/warga/petugas/pengajuan_petugas_page.dart';
import 'package:saber/features/warga/petugas/status_verifikasi_page.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 11, 9);

  FakeSaberRepository build({bool demo = false}) => FakeSaberRepository(
    demo: demo,
    clock: () => now,
  );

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
      expect(daftar.first.judul, contains('Pengajuan'));
    });
  });

  group('layar petugas', () {
    testWidgets('formulir menolak isian kosong', (WidgetTester tester) async {
      await tester.pumpWidget(
        bungkus(repo: build(), anak: const PengajuanPetugasPage()),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Kirim Pengajuan'));
      await tester.pump();

      expect(find.text('Nama lengkap wajib diisi'), findsOneWidget);
    });

    testWidgets('status menunggu tampil di layar verifikasi',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        bungkus(repo: build(demo: true), anak: const StatusVerifikasiPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengajuan sedang diverifikasi'), findsOneWidget);
      expect(find.text('Menunggu'), findsOneWidget);
    });

    testWidgets('notifikasi menampilkan daftar', (WidgetTester tester) async {
      await tester.pumpWidget(
        bungkus(repo: build(demo: true), anak: const NotifikasiPage()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pengajuan sebagai petugas'), findsOneWidget);
    });
  });
}
