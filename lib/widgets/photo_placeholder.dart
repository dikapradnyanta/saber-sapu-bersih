import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:saber/core/theme.dart';

/// Thumbnail laporan.
///
/// Stitch memakai foto unggahan untuk baris daftar dan kartu detail. Aset
/// foto laporan belum ada, jadi dipakai ilustrasi SVG sebagai pengganti.
/// Foto asli akan menggantikan ini setelah bucket Storage siap.
class SaberPhotoPlaceholder extends StatelessWidget {
  const SaberPhotoPlaceholder({
    super.key,
    this.size = 56,
    this.ikon,
    this.assetPath = 'assets/img/saber_svc_report.svg',
  });

  final double size;
  final IconData? ikon;

  /// Ilustrasi SVG yang dipakai sebagai pengganti foto unggahan.
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    if (ikon == null) {
      return SizedBox(
        width: size,
        height: size,
        child: SvgPicture.asset(
          assetPath,
          fit: BoxFit.contain,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.sm),
        border: Border.all(color: SaberColors.border),
      ),
      child: Icon(ikon!, size: size * 0.36, color: SaberColors.textSecondary),
    );
  }
}
