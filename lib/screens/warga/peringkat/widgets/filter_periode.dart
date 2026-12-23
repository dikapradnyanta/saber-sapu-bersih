import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/screens/warga/peringkat/periode.dart';

/// Tab filter periode di atas panggung.
class FilterPeriode extends StatelessWidget {
  const FilterPeriode({super.key, required this.periode, required this.onUbah});

  final Periode periode;
  final ValueChanged<Periode> onUbah;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.xs),
      decoration: BoxDecoration(
        color: SaberColors.primaryDark.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: Periode.values.map((Periode p) {
          final bool aktif = p == periode;
          return Expanded(
            child: GestureDetector(
              onTap: () => onUbah(p),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xs),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: aktif ? SaberColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  p.label,
                  style: SaberTypography.labelSm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: aktif ? SaberColors.primaryDark : SaberColors.onPrimary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
