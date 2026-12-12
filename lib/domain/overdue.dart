import 'report_status.dart';

/// Batas waktu laporan dianggap terlambat.
const Duration batasTerlambat = Duration(hours: 48);

/// True kalau laporan belum selesai dalam [batas] sejak dibuat.
///
/// Laporan Selesai dan Ditolak tidak pernah terlambat.
bool isOverdue({
  required DateTime dibuatPada,
  required DateTime now,
  required ReportStatus status,
  Duration batas = batasTerlambat,
}) {
  if (isTerminalStatus(status)) return false;
  return now.toUtc().difference(dibuatPada.toUtc()) >= batas;
}
