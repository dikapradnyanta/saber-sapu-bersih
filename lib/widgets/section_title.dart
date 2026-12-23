import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Judul bagian dengan aksi teks opsional di kanan.
///
/// [besar] memakai ukuran judul 18 (beranda), selain itu 16 (form dan detail).
class SaberSectionTitle extends StatelessWidget {
  const SaberSectionTitle({
    super.key,
    required this.judul,
    this.aksi,
    this.onAksi,
    this.aksiWarna = SaberColors.textVariant,
    this.besar = false,
  });

  final String judul;
  final String? aksi;
  final VoidCallback? onAksi;
  final Color aksiWarna;
  final bool besar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          judul,
          style: (besar ? SaberTypography.titleLg : SaberTypography.titleMd)
              .copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.textPrimary,
              ),
        ),
        if (aksi != null)
          GestureDetector(
            onTap: onAksi,
            child: Text(
              aksi!,
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: aksiWarna,
              ),
            ),
          ),
      ],
    );
  }
}
