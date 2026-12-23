import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Kartu pilihan peran.
class KartuPeran extends StatelessWidget {
  const KartuPeran({
    super.key,
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    required this.dipilih,
    required this.onTap,
  });

  final IconData ikon;
  final String judul;
  final String deskripsi;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dipilih ? SaberColors.surfaceContainer : SaberColors.surface,
      borderRadius: BorderRadius.circular(SaberRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(SaberSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SaberRadius.lg),
            border: Border.all(
              color: dipilih ? SaberColors.primary : SaberColors.border,
              width: dipilih ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          ikon,
                          size: 22,
                          color: dipilih ? SaberColors.primaryDark : SaberColors.textVariant,
                        ),
                        const SizedBox(width: SaberSpacing.sm),
                        Text(
                          judul,
                          style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Text(
                      deskripsi,
                      style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SaberSpacing.md),
              Icon(
                dipilih ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 22,
                color: dipilih ? SaberColors.primaryDark : SaberColors.disabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
