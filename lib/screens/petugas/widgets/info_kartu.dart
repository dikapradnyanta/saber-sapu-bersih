import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Kartu putih berisi daftar baris informasi.
class InfoKartu extends StatelessWidget {
  const InfoKartu({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}

/// Satu baris ikon + label + nilai di dalam [InfoKartu].
class InfoBaris extends StatelessWidget {
  const InfoBaris({
    super.key,
    required this.ikon,
    required this.label,
    required this.nilai,
  });

  final IconData ikon;
  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(ikon, size: 20, color: SaberColors.primary),
        const SizedBox(width: SaberSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                nilai,
                style: SaberTypography.bodyMd.copyWith(
                  color: SaberColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
