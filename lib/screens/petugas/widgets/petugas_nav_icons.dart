import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:saber/core/theme.dart';

/// Ikon SVG duotone untuk 4 tab navigasi petugas sesuai desain Stitch.
class PetugasNavIcon extends StatelessWidget {
  const PetugasNavIcon({
    super.key,
    required this.jenis,
    required this.aktif,
  });

  final PetugasNavTab jenis;
  final bool aktif;

  static String _hex(Color c) {
    final int argb = c.toARGB32();
    return '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final String stroke = _hex(
      aktif ? SaberColors.primaryDark : SaberColors.textVariant,
    );
    final String fill = aktif ? _hex(SaberColors.primaryTint) : 'none';

    final String svg = switch (jenis) {
      PetugasNavTab.tugas => '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="4" y="4" width="16" height="16" rx="4" fill="$fill" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}"/>
  <path d="M8.5 12L11 14.5L15.5 9.5" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
      PetugasNavTab.peta => '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M9 4.5L4 6.5V19.5L9 17.5L15 19.5L20 17.5V4.5L15 6.5L9 4.5Z" fill="$fill" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}" stroke-linejoin="round"/>
  <path d="M9 4.5V17.5M15 6.5V19.5" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}"/>
</svg>''',
      PetugasNavTab.riwayat => '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <circle cx="12" cy="12" r="8" fill="$fill" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}"/>
  <path d="M12 8V12.5L15 14" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}" stroke-linecap="round"/>
</svg>''',
      PetugasNavTab.profil => '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <circle cx="12" cy="8.5" r="3.5" fill="$fill" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}"/>
  <path d="M5.5 19.5C6.4 16.4 8.9 14.5 12 14.5C15.1 14.5 17.6 16.4 18.5 19.5" stroke="$stroke" stroke-width="${aktif ? '2' : '1.75'}" stroke-linecap="round"/>
</svg>''',
    };

    return SvgPicture.string(svg, width: 24, height: 24);
  }
}

enum PetugasNavTab { tugas, peta, riwayat, profil }
