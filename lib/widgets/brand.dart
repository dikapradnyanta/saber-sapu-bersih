import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Logo SaBer di pojok kiri atas: ikon truk + nama aplikasi.
class SaberBrandMark extends StatelessWidget {
  const SaberBrandMark({super.key, this.color = SaberColors.primaryDark, this.size = 24});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Latar gelap/teal memakai lambang putih; latar terang memakai lambang hijau.
    final String asset = color == SaberColors.onPrimary
        ? 'assets/img/saber_icon_white.png'
        : 'assets/img/saber_icon.png';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          asset,
          height: size,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: SaberSpacing.sm),
        Text('SaBer', style: SaberTypography.titleMd.copyWith(fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }
}
