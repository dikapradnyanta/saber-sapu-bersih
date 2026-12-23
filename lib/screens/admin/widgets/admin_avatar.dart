import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Avatar lingkaran berisi inisial.
class AdminAvatar extends StatelessWidget {
  const AdminAvatar({super.key, required this.nama, this.radius = 18});

  final String nama;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final List<String> bagian = nama.trim().split(RegExp(r'\s+'));
    final String inisial = bagian.length > 1
        ? '${bagian.first[0]}${bagian[1][0]}'.toUpperCase()
        : nama.trim().isEmpty
            ? '?'
            : nama.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: SaberColors.primaryTint,
      child: Text(
        inisial,
        style: SaberTypography.labelSm.copyWith(
          color: SaberColors.primaryDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
