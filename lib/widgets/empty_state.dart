import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Tampilan layar kosong, dipakai saat tidak ada data.
class SaberEmptyState extends StatelessWidget {
  const SaberEmptyState({
    super.key,
    required this.judul,
    required this.deskripsi,
    this.ikon = Icons.inbox_outlined,
    this.aksi,
  });

  final String judul;
  final String deskripsi;
  final IconData ikon;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SaberSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: SaberColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: Icon(ikon, size: 32, color: SaberColors.primaryDark),
            ),
            const SizedBox(height: SaberSpacing.lg),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
            ),
            const SizedBox(height: SaberSpacing.sm),
            Text(
              deskripsi,
              textAlign: TextAlign.center,
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            ),
            if (aksi != null) ...[
              const SizedBox(height: SaberSpacing.xl),
              aksi!,
            ],
          ],
        ),
      ),
    );
  }
}
