import 'package:saber/domain/report_status.dart';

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
