import 'report_status.dart';

/// Poin yang didapat warga saat satu laporannya selesai.
const int poinPerLaporanSelesai = 10;

/// Poin yang bertambah karena perpindahan status [from] ke [to].
///
/// Poin hanya bertambah sekali, saat laporan pertama kali menjadi Selesai.
/// Perpindahan yang tidak diizinkan tidak menambah poin.
int pointsForTransition(ReportStatus from, ReportStatus to) {
  if (!canTransition(from, to)) return 0;
  return to == ReportStatus.selesai ? poinPerLaporanSelesai : 0;
}
