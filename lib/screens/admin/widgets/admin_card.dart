import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Kartu putih dengan garis tipis, dipakai di seluruh panel admin.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = SaberColors.surface,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
      ),
      child: child,
    );
  }
}
