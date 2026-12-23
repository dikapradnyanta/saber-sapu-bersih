import 'package:flutter_test/flutter_test.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/models.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 12, 10);

  FakeSaberRepository build({bool demo = false}) =>
      FakeSaberRepository(demo: demo, clock: () => now);

  group('akun dan peran', () {
    test('masuk menentukan peran dari email', () async {
      final FakeSaberRepository repo = build();

      expect(
        (await repo.masuk(email: 'warga@saber.test', sandi: 'x')).role,
        UserRole.warga,
      );
      expect(
        (await repo.masuk(email: 'petugas@saber.test', sandi: 'x')).role,
        UserRole.petugas,
      );
      expect(
        (await repo.masuk(email: 'admin@saber.test', sandi: 'x')).role,
        UserRole.admin,
      );
    });

    test('keluar menghapus sesi', () async {
      final FakeSaberRepository repo = build();
      await repo.masuk(email: 'warga@saber.test', sandi: 'x');

      expect(repo.penggunaSaatIni, isNotNull);
      await repo.keluar();
      expect(repo.penggunaSaatIni, isNull);
    });

    test('daftar akun baru selalu warga', () async {
      final FakeSaberRepository repo = build();

      final Profile profil = await repo.daftarAkun(
        nama: 'Putu Ayu',
        email: 'baru@saber.test',
        sandi: 'x',
      );

      expect(profil.role, UserRole.warga);
      expect(profil.nama, 'Putu Ayu');
    });
  });

  group('alur admin', () {
    test('kode undangan baru dibuat 8 karakter dan bisa dipakai sesuai kuota', () async {
      final FakeSaberRepository repo = build();
      await repo.masuk(email: 'admin@saber.test', sandi: 'x');

      final String kode = await repo.buatKodeUndangan(
        masaBerlaku: const Duration(days: 7),
        wilayah: 'Denpasar Selatan',
        kuota: 2,
      );

      expect(kode.length, 8);
      expect(
        (await repo.daftarKodeUndangan()).map((InviteCode k) => k.kode),
        contains(kode),
      );

      final Profile warga = await repo.masuk(email: 'warga@saber.test', sandi: 'x');
      expect(await repo.pakaiKodeUndangan(kode: kode, userId: warga.id), isTrue);
      expect(repo.penggunaSaatIni?.role, UserRole.petugas);

      expect(await repo.pakaiKodeUndangan(kode: kode, userId: 'warga-2'), isTrue);
      expect(await repo.pakaiKodeUndangan(kode: kode, userId: 'warga-3'), isFalse);
    });

    test('ringkasan hanya untuk admin', () async {
      final FakeSaberRepository repo = build();

      await repo.masuk(email: 'warga@saber.test', sandi: 'x');
      expect(await repo.ringkasanAdmin(), isNull);

      await repo.masuk(email: 'admin@saber.test', sandi: 'x');
      expect(await repo.ringkasanAdmin(), isNotNull);
    });

    test('setujui pengajuan menaikkan peran pemohon jadi petugas', () async {
      final FakeSaberRepository repo = build(demo: true);
      await repo.masuk(email: 'warga@saber.test', sandi: 'x');

      final PetugasApplication pengajuan = await repo.ajukanPetugas(
        userId: 'warga-1',
        namaLengkap: 'Warga Uji',
        instansi: 'DLH Kota',
        noHp: '08123456789',
        noIdentitas: 'ID-001',
        alasan: 'Ingin membantu',
      );
      expect(pengajuan.status, PengajuanStatus.menunggu);

      await repo.masuk(email: 'admin@saber.test', sandi: 'x');
      await repo.prosesPengajuanPetugas(
        pengajuanId: pengajuan.id,
        status: PengajuanStatus.disetujui,
        catatanAdmin: 'Coba',
      );

      final Profile? pemohon = await repo.profil('warga-1');
      expect(pemohon?.role, UserRole.petugas);
    });
  });
}
