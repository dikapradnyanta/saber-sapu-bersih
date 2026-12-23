import 'package:saber/models/pengajuan_petugas.dart';
import 'package:saber/models/ringkasan_admin.dart';

/// Akses data khusus panel admin.
abstract interface class AdminRepository {
  /// Semua pengajuan petugas. Hanya admin yang boleh memanggilnya.
  Future<List<PetugasApplication>> daftarPengajuanPetugas();

  /// Memproses pengajuan petugas: setujui atau tolak dengan catatan admin.
  Future<void> prosesPengajuanPetugas({
    required String pengajuanId,
    required PengajuanStatus status,
    String? catatanAdmin,
  });

  /// Menugaskan petugas untuk menangani sebuah laporan.
  Future<void> tugaskanPetugas({
    required String laporanId,
    required String petugasId,
  });

  /// Ringkasan untuk dashboard admin, null kalau bukan admin.
  Future<RingkasanAdmin?> ringkasanAdmin();
}
