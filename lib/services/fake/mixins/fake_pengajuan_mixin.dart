import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/models/notifikasi.dart';
import 'package:saber/services/fake/fake_saber_state.dart';

/// Pengajuan sebagai petugas, versi in-memory.
mixin FakePengajuanMixin on FakeSaberState {
  @override
  Future<PetugasApplication> ajukanPetugas({
    required String userId,
    required String namaLengkap,
    required String instansi,
    required String noHp,
    required String noIdentitas,
    required String alasan,
    String? dokumenUrl,
  }) async {
    final PetugasApplication baru = PetugasApplication(
      id: 'pengajuan-${++counter}',
      userId: userId,
      namaLengkap: namaLengkap,
      instansi: instansi,
      noHp: noHp,
      noIdentitas: noIdentitas,
      alasan: alasan,
      status: PengajuanStatus.menunggu,
      dibuatPada: clock(),
      dokumenUrl: dokumenUrl,
    );
    pengajuan.add(baru);
    notifikasi.add(
      Notifikasi(
        id: 'notif-pengajuan-${baru.id}',
        userId: userId,
        judul: 'Pengajuan sebagai petugas',
        pesan: 'Status pengajuanmu: ${pengajuanStatusLabels[baru.status]!}',
        waktu: baru.dibuatPada,
        jenis: NotifikasiJenis.petugas,
      ),
    );
    return baru;
  }

  @override
  Future<PetugasApplication?> pengajuanPetugas(String userId) async {
    final List<PetugasApplication> milik = pengajuan
        .where((PetugasApplication p) => p.userId == userId)
        .toList()
      ..sort((PetugasApplication a, PetugasApplication b) =>
          b.dibuatPada.compareTo(a.dibuatPada));
    return milik.isEmpty ? null : milik.first;
  }
}
