import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Slot cadangan saran AI di detail laporan petugas.
class SlotSaranAi extends StatelessWidget {
  const SlotSaranAi({
    super.key,
    required this.aiLabel,
    required this.aiSkor,
  });

  final String? aiLabel;
  final double? aiSkor;

  @override
  Widget build(BuildContext context) {
    final bool adaSaran = aiLabel != null && aiLabel!.trim().isNotEmpty;
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.md),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome_outlined, color: SaberColors.accent),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Text(
              adaSaran
                  ? 'Saran AI: $aiLabel${aiSkor != null ? ' (${(aiSkor! * 100).toStringAsFixed(0)}%)' : ''}'
                  : 'Saran AI belum tersedia',
              style: SaberTypography.bodyMd.copyWith(
                color: SaberColors.textVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
