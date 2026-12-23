import 'package:saber/models/pengajuan_petugas.dart';

/// Akses data pengajuan sebagai petugas.
abstract interface class PengajuanRepository {
  /// Mengirim pengajuan sebagai petugas. Statusnya langsung [PengajuanStatus.menunggu].
  Future<PetugasApplication> ajukanPetugas({
    required String userId,
    required String namaLengkap,
    required String instansi,
    required String noHp,
    required String noIdentitas,
    required String alasan,
    String? dokumenUrl,
  });

  /// Pengajuan petugas terakhir milik pengguna, atau null kalau belum pernah.
  Future<PetugasApplication?> pengajuanPetugas(String userId);
}
