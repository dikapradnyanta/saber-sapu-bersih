import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Judul kelompok notifikasi.
class JudulKelompok extends StatelessWidget {
  const JudulKelompok({super.key, required this.judul});

  final String judul;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SaberSpacing.sm),
      child: Text(
        judul,
        style: SaberTypography.titleMd.copyWith(
          fontWeight: FontWeight.w600,
          color: SaberColors.textPrimary,
        ),
      ),
    );
  }
}
