import 'package:saber/models/laporan.dart';
import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/models/profil.dart';
import 'package:saber/models/ringkasan_admin.dart';
import 'package:saber/services/fake/fake_saber_state.dart';

/// Khusus panel admin, versi in-memory.
mixin FakeAdminMixin on FakeSaberState {
  @override
  Future<List<PetugasApplication>> daftarPengajuanPetugas() async =>
      List.unmodifiable(pengajuan);

  @override
  Future<void> prosesPengajuanPetugas({
    required String pengajuanId,
    required PengajuanStatus status,
    String? catatanAdmin,
  }) async {
    final int index = pengajuan.indexWhere(
      (PetugasApplication p) => p.id == pengajuanId,
    );
    if (index < 0) {
      throw StateError('Pengajuan $pengajuanId tidak ditemukan');
    }
    final PetugasApplication lama = pengajuan[index];
    if (lama.status != PengajuanStatus.menunggu) {
      throw StateError('Pengajuan sudah diproses');
    }

    final DateTime now = clock();
    pengajuan[index] = PetugasApplication(
      id: lama.id,
      userId: lama.userId,
      namaLengkap: lama.namaLengkap,
      instansi: lama.instansi,
      noHp: lama.noHp,
      noIdentitas: lama.noIdentitas,
      alasan: lama.alasan,
      status: status,
      dibuatPada: lama.dibuatPada,
      dokumenUrl: lama.dokumenUrl,
      catatanAdmin: catatanAdmin,
      diprosesOleh: pengguna?.id,
      diprosesPada: now,
    );

    if (status == PengajuanStatus.disetujui) {
      final int profilIndex =
          profiles.indexWhere((Profile p) => p.id == lama.userId);
      if (profilIndex >= 0 &&
          profiles[profilIndex].role == UserRole.warga) {
        profiles[profilIndex] =
            profiles[profilIndex].copyWith(role: UserRole.petugas);
      }
    }
  }

  @override
  Future<void> tugaskanPetugas({
    required String laporanId,
    required String petugasId,
  }) async {
    final int index = reports.indexWhere((Report r) => r.id == laporanId);
    if (index < 0) return;
    reports[index] = reports[index].copyWith(petugasId: petugasId);
  }

  @override
  Future<RingkasanAdmin?> ringkasanAdmin() async {
    if (pengguna?.role != UserRole.admin) return null;
    return RingkasanAdmin(
      jumlahPetugas:
          profiles.where((Profile p) => p.role == UserRole.petugas).length,
      jumlahKontributor:
          reports.map((Report r) => r.pelaporId).toSet().length,
      pengajuanMenunggu: pengajuan
          .where((PetugasApplication p) => p.status == PengajuanStatus.menunggu)
          .length,
    );
  }
}
