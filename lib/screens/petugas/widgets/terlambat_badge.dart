import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/domain/overdue.dart';
import 'package:saber/domain/report_status.dart';

/// Badge "Terlambat" yang dihitung otomatis dari [dibuatPada] dan [status].
///
/// Memakai [isOverdue] di `lib/domain/overdue.dart` (tidak disimpan di DB).
/// Mengembalikan [SizedBox.shrink] jika belum terlambat atau berstatus akhir.
class SaberTerlambatBadge extends StatelessWidget {
  const SaberTerlambatBadge({
    super.key,
    required this.dibuatPada,
    required this.status,
    this.sekarang,
  });

  final DateTime dibuatPada;
  final ReportStatus status;

  /// Opsional untuk pengujian deterministik; default [DateTime.now].
  final DateTime Function()? sekarang;

  @override
  Widget build(BuildContext context) {
    final DateTime now = (sekarang ?? DateTime.now)();
    if (!isOverdue(dibuatPada: dibuatPada, now: now, status: status)) {
      return const SizedBox.shrink();
    }

    return const SaberStatusBadge(
      label: 'Terlambat',
      color: SaberColors.statusTerlambat,
    );
  }
}
