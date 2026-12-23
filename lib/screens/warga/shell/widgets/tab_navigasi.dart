import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Tab biasa: ikon di atas label.
class TabNavigasi extends StatelessWidget {
  const TabNavigasi({
    super.key,
    required this.label,
    required this.ikon,
    required this.aktif,
    required this.onTap,
    this.ikonKustom,
  });

  final String label;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;
  final Widget? ikonKustom;

  @override
  Widget build(BuildContext context) {
    final Color warna = aktif ? SaberColors.primaryDark : SaberColors.textVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ikonKustom ?? Icon(ikon, size: 24, color: warna),
              const SizedBox(height: SaberSpacing.xs),
              Text(
                label,
                style: SaberTypography.labelSm.copyWith(color: warna),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
