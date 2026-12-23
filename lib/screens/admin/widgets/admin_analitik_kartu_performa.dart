import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/screens/admin/admin_stats.dart';
import 'admin_card.dart';
import 'admin_chip.dart';

/// Kartu performa per kecamatan di analitik wilayah.
class AnalitikKartuPerforma extends StatelessWidget {
  const AnalitikKartuPerforma({
    super.key,
    required this.laporan,
    required this.perBorough,
    required this.tertinggi,
  });

  final List<Report> laporan;
  final Map<String, int> perBorough;
  final int tertinggi;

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
                  'Performa per Kecamatan',
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              const AdminChip(label: 'Tuntas', warna: SaberColors.statusSelesai),
              const SizedBox(width: 6),
              const AdminChip(label: 'Proses', warna: SaberColors.statusDiangkut),
              const SizedBox(width: 6),
              const AdminChip(label: 'Terlambat', warna: SaberColors.statusTerlambat),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          for (final String borough in boroughDenpasar)
            Padding(
              padding: const EdgeInsets.only(bottom: SaberSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          borough,
                          style: SaberTypography.titleMd.copyWith(
                            color: SaberColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${perBorough[borough] ?? 0} laporan',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: tertinggi == 0 ? 0 : (perBorough[borough] ?? 0) / tertinggi,
                      minHeight: 8,
                      backgroundColor: SaberColors.primaryTint,
                      color: SaberColors.primary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
