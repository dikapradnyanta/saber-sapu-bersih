import '../domain/report_status.dart';
import 'models.dart';

/// Lapisan akses data Saber.
///
/// Semua layar memakai interface ini, bukan implementasi khusus. Ganti
/// sumber data cukup di `repository_factory.dart`.
abstract interface class SaberRepository {
  Future<List<Profile>> daftarProfil();

  Future<Profile?> profil(String id);

  Future<List<Report>> daftarLaporan();

  Future<List<Report>> laporanSaya(String pelaporId);

  /// Membuat laporan baru.
  ///
  /// Lempar [DuplicateReportException] kalau ada laporan lain yang dianggap
  /// duplikat, dan [InvalidStatusTransitionException] kalau perpindahan
  /// status tidak diizinkan.
  Future<Report> kirimLaporan({
    required String pelaporId,
    required double lat,
    required double lon,
    required String keterangan,
    String? alamat,
    String? jenisSampah,
    String? fotoUrl,
    String? aiLabel,
    double? aiSkor,
  });

  Future<Report> ubahStatus(
    String laporanId,
    ReportStatus status, {
    String? catatan,
  });

  Future<List<ReportStatusLog>> statusLog(String laporanId);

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

  /// Memakai kode undangan petugas.
  ///
  /// True kalau kode ada, belum dipakai, dan belum kedaluwarsa. Kode yang
  /// dipakai tidak bisa dipakai akun lain.
  Future<bool> pakaiKodeUndangan({required String kode, required String userId});

  /// Notifikasi dalam aplikasi milik pengguna, terbaru di awal.
  Future<List<Notifikasi>> daftarNotifikasi(String userId);

  /// Menandai semua notifikasi milik pengguna sebagai sudah dibaca.
  Future<void> tandaiNotifikasiDibaca(String userId);

  /// Profil akun yang sedang masuk, null kalau belum ada sesi.
  Profile? get penggunaSaatIni;

  /// Masuk dengan email dan kata sandi.
  ///
  /// Lempar [AuthException] kalau email atau kata sandi salah.
  Future<Profile> masuk({required String email, required String sandi});

  /// Membuat akun baru. Peran awal selalu warga.
  Future<Profile> daftarAkun({
    required String nama,
    required String email,
    required String sandi,
  });

  /// Mengakhiri sesi.
  Future<void> keluar();

  /// Semua pengajuan petugas. Hanya admin yang boleh memanggilnya.
  Future<List<PetugasApplication>> daftarPengajuanPetugas();

  /// Memproses pengajuan petugas: setujui atau tolak dengan catatan admin.
  Future<void> prosesPengajuanPetugas({
    required String pengajuanId,
    required PengajuanStatus status,
    String? catatanAdmin,
  });

  /// Semua kode undangan. Hanya admin yang boleh memanggilnya.
  Future<List<InviteCode>> daftarKodeUndangan();

  /// Membuat kode undangan dan mengembalikan kodenya.
  Future<String> buatKodeUndangan({
    required Duration masaBerlaku,
    String? wilayah,
    int kuota = 1,
  });

  /// Mengubah status kode undangan (dicabut atau diarsipkan).
  Future<void> setStatusKodeUndangan({
    required String kode,
    required KodeStatus status,
  });

  /// Menghapus kode undangan.
  Future<void> hapusKodeUndangan(String kode);

  /// Menugaskan petugas untuk menangani sebuah laporan.
  Future<void> tugaskanPetugas({
    required String laporanId,
    required String petugasId,
  });

  /// Ringkasan untuk dashboard admin, null kalau bukan admin.
  Future<RingkasanAdmin?> ringkasanAdmin();
}

/// Laporan baru ditolak karena ada laporan lain yang terlalu dekat.
class DuplicateReportException implements Exception {
  const DuplicateReportException({required this.distanceMeters});

  final double distanceMeters;

  @override
  String toString() =>
      'DuplicateReportException: laporan duplikat dalam '
      '${distanceMeters.toStringAsFixed(1)} meter';
}

/// Perpindahan status tidak mengikuti urutan yang diizinkan.
class InvalidStatusTransitionException implements Exception {
  const InvalidStatusTransitionException({
    required this.dari,
    required this.ke,
  });

  final ReportStatus dari;
  final ReportStatus ke;

  @override
  String toString() =>
      'InvalidStatusTransitionException: $dari ke $ke tidak diizinkan';
}

/// Gagal masuk atau pendaftaran.
class AuthException implements Exception {
  const AuthException(this.pesan);

  final String pesan;

  @override
  String toString() => 'AuthException: $pesan';
}
