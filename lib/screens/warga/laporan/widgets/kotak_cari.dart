import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Kotak kecil "mencari..." saat permintaan alamat sedang jalan.
class KotakCari extends StatelessWidget {
  const KotakCari({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SaberSpacing.lg,
        vertical: SaberSpacing.md,
      ),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x141F2937), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: SaberSpacing.md),
          Text(
            'Mencari alamat…',
            style: SaberTypography.bodyMd.copyWith(
              color: SaberColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
