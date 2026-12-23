import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Label grup di sidebar admin, contoh "MENU" atau "UMUM".
class AdminShellLabel extends StatelessWidget {
  const AdminShellLabel(this.teks, {super.key});

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, SaberSpacing.lg, 24, 8),
      child: Text(
        teks,
        style: SaberTypography.labelSm.copyWith(
          color: SaberColors.textVariant,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
