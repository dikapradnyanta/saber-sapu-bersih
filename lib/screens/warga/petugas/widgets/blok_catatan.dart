import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Catatan admin untuk pengajuan yang ditolak.
class BlokCatatan extends StatelessWidget {
  const BlokCatatan({super.key, required this.catatan});

  final String catatan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.primaryTint,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan Admin DLHK',
            style: SaberTypography.titleMd.copyWith(
              fontWeight: FontWeight.w600,
              color: SaberColors.primaryDark,
            ),
          ),
          const SizedBox(height: SaberSpacing.sm),
          Text(
            catatan,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
        ],
      ),
    );
  }
}
