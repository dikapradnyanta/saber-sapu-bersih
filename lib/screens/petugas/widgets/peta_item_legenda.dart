import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Satu butir legenda warna status di peta petugas.
class ItemLegenda extends StatelessWidget {
  const ItemLegenda({
    super.key,
    required this.label,
    required this.warna,
  });

  final String label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: SaberSpacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: SaberSpacing.xs),
          Text(
            label,
            style: SaberTypography.labelSm.copyWith(
              color: SaberColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
