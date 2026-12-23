import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Kartu identitas: avatar, nama, dan wilayah.
class KartuIdentitas extends StatelessWidget {
  const KartuIdentitas({
    super.key,
    required this.nama,
    required this.kecamatan,
    required this.jalan,
  });

  final String nama;
  final String kecamatan;
  final String jalan;

  @override
  Widget build(BuildContext context) {
    final String inisial = nama.trim().isEmpty ? '?' : nama.trim()[0].toUpperCase();

    return SaberSurfaceCard(
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: SaberColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Text(
              inisial,
              style: SaberTypography.titleLg.copyWith(color: SaberColors.primaryDark),
            ),
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SaberTypography.titleLg.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
                Text(
                  kecamatan,
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
                if (jalan.isNotEmpty)
                  Text(
                    jalan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: SaberColors.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.edit, size: 18, color: SaberColors.primaryDark),
          ),
        ],
      ),
    );
  }
}
