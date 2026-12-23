import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/screens/admin/admin_stats.dart';
import 'admin_card.dart';
import 'admin_chip.dart';
import 'admin_progress_gauge.dart';

/// Kartu progres penanganan di dashboard admin.
class DashboardKartuProgres extends StatelessWidget {
  const DashboardKartuProgres({super.key, required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Progres Penanganan',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
          ),
          Center(child: AdminProgressGauge(nilai: stats.persenTuntas, label: 'Laporan Selesai')),
          const SizedBox(height: SaberSpacing.md),
          Wrap(
            spacing: SaberSpacing.sm,
            runSpacing: SaberSpacing.sm,
            children: [
              AdminChip(
                label: 'Tuntas ${stats.tuntas}',
                warna: SaberColors.statusSelesai,
              ),
              AdminChip(
                label: 'Diangkut ${stats.diakut}',
                warna: SaberColors.statusDiangkut,
              ),
              AdminChip(
                label: 'Menunggu ${stats.perluTindakan}',
                warna: SaberColors.statusDilaporkan,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
