import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris menu dengan ikon dan panah.
class BarisMenu extends StatelessWidget {
  const BarisMenu({
    super.key,
    required this.ikon,
    required this.judul,
    required this.onTap,
    this.nilai,
  });

  final IconData ikon;
  final String judul;
  final VoidCallback onTap;
  final String? nilai;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
        child: Row(
          children: [
            Icon(ikon, size: 20, color: SaberColors.primaryDark),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Text(
                judul,
                style: SaberTypography.bodyMd.copyWith(
                  color: SaberColors.textPrimary,
                ),
              ),
            ),
            if (nilai != null)
              Text(
                nilai!,
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            const Icon(Icons.chevron_right, size: 20, color: SaberColors.textSecondary),
          ],
        ),
      ),
    );
  }
}
