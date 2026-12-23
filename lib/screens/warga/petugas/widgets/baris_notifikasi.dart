import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';

/// Satu baris notifikasi.
class BarisNotifikasi extends StatelessWidget {
  const BarisNotifikasi({super.key, required this.notifikasi});

  final Notifikasi notifikasi;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: SaberSpacing.md),
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: SaberColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Icon(_ikon, size: 20, color: SaberColors.primaryDark),
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notifikasi.judul,
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.textPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xs),
                Text(
                  notifikasi.pesan,
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
                const SizedBox(height: SaberSpacing.sm),
                Row(
                  children: [
                    Text(
                      formatWaktuRelatif(notifikasi.waktu),
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textSecondary,
                      ),
                    ),
                    if (notifikasi.badge != null) ...[
                      const SizedBox(width: SaberSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: SaberColors.primaryTint,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          notifikasi.badge!,
                          style: SaberTypography.labelSm.copyWith(
                            fontWeight: FontWeight.w600,
                            color: SaberColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (!notifikasi.dibaca)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: SaberColors.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  IconData get _ikon => switch (notifikasi.jenis) {
        NotifikasiJenis.laporan => Icons.description_outlined,
        NotifikasiJenis.poin => Icons.stars_outlined,
        NotifikasiJenis.petugas => Icons.assignment_turned_in_outlined,
        NotifikasiJenis.peringkat => Icons.leaderboard_outlined,
      };
}
