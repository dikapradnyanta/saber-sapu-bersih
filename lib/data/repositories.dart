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

  Future<Report> ubahStatus(String laporanId, ReportStatus status);

  Future<List<ReportStatusLog>> statusLog(String laporanId);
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
