import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Satu item pada strip metrik 3 kolom di layar petugas.
class PetugasKpiItem {
  const PetugasKpiItem({
    required this.nilai,
    required this.label,
    required this.latar,
    required this.warnaTeks,
    this.borderColor,
  });

  final String nilai;
  final String label;
  final Color latar;
  final Color warnaTeks;
  final Color? borderColor;
}

/// Strip metrik 3 kolom yang dipakai di Beranda Petugas dan Profil Petugas.
class PetugasKpiStrip extends StatelessWidget {
  const PetugasKpiStrip({super.key, required this.items});

  final List<PetugasKpiItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: SaberSpacing.sm),
          Expanded(child: _KartuKpi(item: items[i])),
        ],
      ],
    );
  }
}

class _KartuKpi extends StatelessWidget {
  const _KartuKpi({required this.item});

  final PetugasKpiItem item;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SaberSpacing.sm,
        vertical: SaberSpacing.md,
      ),
      decoration: BoxDecoration(
        color: item.latar,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: item.borderColor == null
            ? null
            : Border.all(color: item.borderColor!),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            item.nilai,
            style: SaberTypography.headlineLg.copyWith(
              color: item.warnaTeks,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: SaberSpacing.xs),
          Text(
            item.label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SaberTypography.labelSm.copyWith(color: item.warnaTeks),
          ),
        ],
      ),
    );
  }
}
