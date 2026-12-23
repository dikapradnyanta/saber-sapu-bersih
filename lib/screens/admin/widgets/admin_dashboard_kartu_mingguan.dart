import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/screens/admin/admin_stats.dart';
import 'admin_bar_chart.dart';
import 'admin_card.dart';
import 'admin_chip.dart';

/// Kartu grafik laporan mingguan di dashboard admin.
class DashboardKartuMingguan extends StatelessWidget {
  const DashboardKartuMingguan({super.key, required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Analitik Laporan Mingguan',
                  style: SaberTypography.titleMd.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
              ),
              AdminChip(
                label: '${stats.persenTuntas.round()}% tuntas',
                warna: SaberColors.primary,
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          AdminBarChart(nilai: stats.laporanPerHari, label: stats.labelHari),
        ],
      ),
    );
  }
}
