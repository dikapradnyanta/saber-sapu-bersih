import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'peta_item_legenda.dart';

/// Legenda warna status di atas peta petugas.
class LegendaPeta extends StatelessWidget {
  const LegendaPeta({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SaberSpacing.md,
        vertical: SaberSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: SaberColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            ItemLegenda(
              label: 'Dilaporkan',
              warna: SaberColors.statusDilaporkan,
            ),
            ItemLegenda(
              label: 'Diverifikasi',
              warna: SaberColors.statusDiverifikasi,
            ),
            ItemLegenda(
              label: 'Diangkut',
              warna: SaberColors.statusDiangkut,
            ),
            ItemLegenda(
              label: 'Selesai',
              warna: SaberColors.statusSelesai,
            ),
            ItemLegenda(
              label: 'Terlambat',
              warna: SaberColors.statusTerlambat,
            ),
          ],
        ),
      ),
    );
  }
}
