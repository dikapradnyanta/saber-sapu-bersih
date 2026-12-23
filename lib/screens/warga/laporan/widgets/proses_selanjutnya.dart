import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Ringkasan proses selanjutnya.
class ProsesSelanjutnya extends StatelessWidget {
  const ProsesSelanjutnya({super.key});

  @override
  Widget build(BuildContext context) {
    const List<(String, IconData)> langkah = [
      ('Laporan tercatat di sistem', Icons.check),
      ('Verifikasi foto & titik oleh petugas', Icons.verified_outlined),
      ('Pembersihan tuntas & poin masuk', Icons.stars_outlined),
    ];

    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.primaryTint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Proses Selanjutnya',
            style: SaberTypography.titleMd.copyWith(
              fontWeight: FontWeight.w600,
              color: SaberColors.primaryDark,
            ),
          ),
          const SizedBox(height: SaberSpacing.md),
          ...langkah.map(
            ((String, IconData) item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xs),
              child: Row(
                children: [
                  Icon(item.$2, size: 18, color: SaberColors.primaryDark),
                  const SizedBox(width: SaberSpacing.md),
                  Expanded(
                    child: Text(
                      item.$1,
                      style: SaberTypography.bodyMd.copyWith(
                        color: SaberColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
