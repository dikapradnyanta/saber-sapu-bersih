import 'package:flutter/material.dart';

import 'package:saber/domain/report_status.dart';
import 'theme.dart';

/// Warna status laporan, sama di semua layar.
Color statusColor(ReportStatus status) => switch (status) {
  ReportStatus.dilaporkan => SaberColors.statusDilaporkan,
  ReportStatus.diverifikasi => SaberColors.statusDiverifikasi,
  ReportStatus.diangkut => SaberColors.statusDiangkut,
  ReportStatus.selesai => SaberColors.statusSelesai,
  ReportStatus.ditolak => SaberColors.statusDitolak,
};

/// Label status untuk daftar dan detail.
String statusLabel(ReportStatus status) => reportStatusLabels[status]!;

/// Keterangan singkat status, mengikuti gaya Stitch.
String statusHint(ReportStatus status) => switch (status) {
  ReportStatus.dilaporkan => 'Menunggu verifikasi petugas',
  ReportStatus.diverifikasi => 'Diverifikasi · Menunggu angkut',
  ReportStatus.diangkut => 'Sedang diangkut armada',
  ReportStatus.selesai => 'Selesai · +10 poin',
  ReportStatus.ditolak => 'Ditolak petugas',
};
