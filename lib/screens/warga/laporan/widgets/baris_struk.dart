import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris label dan nilai pada kartu struk.
class BarisStruk extends StatelessWidget {
  const BarisStruk({super.key, required this.judul, required this.nilai});

  final String judul;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            judul,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(width: SaberSpacing.md),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: SaberTypography.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
