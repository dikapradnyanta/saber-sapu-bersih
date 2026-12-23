import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Kartu putih SaBer: sudut membulat, garis tipis, dan bayangan lembut.
///
/// Dipakai kartu yang menonjol di layar warga (banner, identitas, ringkasan).
class SaberSurfaceCard extends StatelessWidget {
  const SaberSurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SaberSpacing.lg),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x0F1F2937), blurRadius: 20, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}
