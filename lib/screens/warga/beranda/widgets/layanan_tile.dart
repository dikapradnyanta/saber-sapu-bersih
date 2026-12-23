import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:saber/core/theme.dart';

/// Kotak layanan cepat.
class LayananTile extends StatelessWidget {
  const LayananTile({
    super.key,
    required this.assetPath,
    required this.label,
    required this.onTap,
  });

  final String assetPath;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: SaberSpacing.lg),
        decoration: BoxDecoration(
          color: SaberColors.surface,
          borderRadius: BorderRadius.circular(SaberRadius.md),
          border: Border.all(color: SaberColors.border),
          boxShadow: const [
            BoxShadow(color: Color(0x0D1F2937), blurRadius: 14, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          children: [
            SvgPicture.asset(
              assetPath,
              width: 48,
              height: 48,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: SaberSpacing.sm),
            Text(
              label,
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
