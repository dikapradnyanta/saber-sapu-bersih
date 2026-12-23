import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Banner kampanye di beranda.
class BannerKampanye extends StatelessWidget {
  const BannerKampanye({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SaberSurfaceCard(
        child: Row(
          children: [
            const SaberIllustrationView(SaberIllustration.lapor, width: 96),
            const SizedBox(width: SaberSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Lapor Cepat, Kota Bersih',
                    style: SaberTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SaberColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: SaberSpacing.xs),
                  Text(
                    'Raih +10 poin tiap laporan tuntas diangkut.',
                    style: SaberTypography.bodyMd.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                  const SizedBox(height: SaberSpacing.sm),
                  Row(
                    children: [
                      Text(
                        'Lapor sekarang',
                        style: SaberTypography.labelSm.copyWith(
                          fontWeight: FontWeight.w600,
                          color: SaberColors.secondary,
                        ),
                      ),
                      const SizedBox(width: SaberSpacing.xs),
                      const Icon(Icons.arrow_forward, size: 16, color: SaberColors.secondary),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
