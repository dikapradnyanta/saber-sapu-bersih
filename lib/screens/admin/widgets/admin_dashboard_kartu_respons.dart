import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/screens/admin/admin_stats.dart';
import 'admin_card.dart';

/// Kartu rata-rata respons di dashboard admin.
class DashboardKartuRespons extends StatelessWidget {
  const DashboardKartuRespons({super.key, required this.stats});

  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final Duration? d = stats.rataRespons;
    final String teks = d == null
        ? '--:--:--'
        : '${d.inHours.toString().padLeft(2, '0')}:'
            '${(d.inMinutes % 60).toString().padLeft(2, '0')}:'
            '${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    return AdminCard(
      color: SaberColors.primaryDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Rata-rata Respons',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.onPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            teks,
            style: SaberTypography.displayLg.copyWith(
              color: SaberColors.onPrimary,
              fontSize: 30,
            ),
          ),
          Text(
            'Target maksimal 48 jam',
            style: SaberTypography.labelSm.copyWith(
              color: SaberColors.onPrimary.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}
