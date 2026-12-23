import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Chip pilihan jenis sampah.
class ChipJenis extends StatelessWidget {
  const ChipJenis({
    super.key,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 44,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.md),
        decoration: BoxDecoration(
          color: aktif ? SaberColors.primaryDark : SaberColors.surface,
          borderRadius: BorderRadius.circular(SaberRadius.sm),
          border: Border.all(
            color: aktif ? SaberColors.primaryDark : SaberColors.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: SaberTypography.labelSm.copyWith(
            fontWeight: FontWeight.w600,
            color: aktif ? SaberColors.onPrimary : SaberColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
