import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Satu kartu angka di ringkasan kontribusi.
class KartuAngka extends StatelessWidget {
  const KartuAngka({
    super.key,
    required this.nilai,
    required this.label,
    required this.latar,
    required this.teks,
    this.garis = false,
  });

  final String nilai;
  final String label;
  final Color latar;
  final Color teks;
  final bool garis;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.md),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: garis
            ? Border.all(color: SaberColors.primary.withValues(alpha: 0.3))
            : null,
      ),
      child: Column(
        children: [
          Text(
            nilai,
            style: SaberTypography.headlineLg.copyWith(color: teks),
          ),
          Text(label, style: SaberTypography.labelSm.copyWith(color: teks)),
        ],
      ),
    );
  }
}
