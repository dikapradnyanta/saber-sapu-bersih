import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Judul dan deskripsi di bagian berwarna.
class TeksOnboarding extends StatelessWidget {
  const TeksOnboarding({
    super.key,
    required this.judul,
    required this.deskripsi,
    this.centered = false,
  });

  final String judul;
  final String deskripsi;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            judul,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: SaberTypography.headlineLg.copyWith(color: SaberColors.onPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            deskripsi,
            textAlign: centered ? TextAlign.center : TextAlign.left,
            style: SaberTypography.bodyMd.copyWith(
              color: SaberColors.onPrimary.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}
