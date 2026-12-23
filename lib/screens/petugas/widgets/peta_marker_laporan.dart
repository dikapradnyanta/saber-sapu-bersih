import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/report_status.dart';

/// Marker laporan pada peta petugas.
class MarkerLaporan extends StatelessWidget {
  const MarkerLaporan({
    super.key,
    required this.laporan,
    required this.terlambat,
    required this.onTap,
  });

  final Report laporan;
  final bool terlambat;
  final VoidCallback onTap;

  IconData get _ikonStatus => switch (laporan.status) {
        ReportStatus.dilaporkan => Icons.report_problem_outlined,
        ReportStatus.diverifikasi => Icons.verified_outlined,
        ReportStatus.diangkut => Icons.local_shipping_outlined,
        ReportStatus.selesai => Icons.check_circle_outline,
        ReportStatus.ditolak => Icons.cancel_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final Color warna =
        terlambat ? SaberColors.statusTerlambat : statusColor(laporan.status);

    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message:
            '${nomorTiket(laporan.id)} · ${statusLabel(laporan.status)}${terlambat ? ' (Terlambat)' : ''}',
        child: Container(
          decoration: BoxDecoration(
            color: warna,
            shape: BoxShape.circle,
            border: Border.all(color: SaberColors.surface, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            terlambat ? Icons.warning_amber_rounded : _ikonStatus,
            color: SaberColors.onPrimary,
            size: 20,
          ),
        ),
      ),
    );
  }
}
