import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/screens/admin/admin_stats.dart';
import 'admin_card.dart';

/// Kartu eskalasi pos di dashboard admin.
class DashboardKartuEskalasi extends StatelessWidget {
  const DashboardKartuEskalasi({super.key, required this.stats, this.onBuka});

  final AdminStats stats;
  final VoidCallback? onBuka;

  @override
  Widget build(BuildContext context) {
    final String wilayah = stats.petaEskalasi.isEmpty
        ? 'Tidak ada titik terlambat'
        : boroughDariTitik(
            stats.petaEskalasi.first.lat,
            stats.petaEskalasi.first.lon,
          );
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Eskalasi Pos',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            '${stats.terlambat} Titik Lewat 48 Jam',
            style: SaberTypography.headlineLg.copyWith(
              color: SaberColors.statusTerlambat,
            ),
          ),
          Text(
            wilayah,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.md),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onBuka,
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const Text('Buka Peta Eskalasi'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SaberColors.primaryDark,
                side: const BorderSide(color: SaberColors.primary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
