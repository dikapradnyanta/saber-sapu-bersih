import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/report_status.dart';
import 'admin_card.dart';

/// Kartu petugas paling responsif di analitik wilayah.
class AnalitikKartuPetugasResponsif extends StatelessWidget {
  const AnalitikKartuPetugasResponsif({super.key, required this.laporan});

  final List<Report> laporan;

  @override
  Widget build(BuildContext context) {
    final Map<String, int> selesaiPerPetugas = <String, int>{};
    for (final Report r in laporan) {
      if (r.status == ReportStatus.selesai && r.petugasId != null) {
        selesaiPerPetugas[r.petugasId!] =
            (selesaiPerPetugas[r.petugasId!] ?? 0) + 1;
      }
    }
    final List<MapEntry<String, int>> urutan = selesaiPerPetugas.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) =>
          b.value.compareTo(a.value));

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Petugas Paling Responsif',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          if (urutan.isEmpty)
            Text(
              'Belum ada laporan tuntas yang ditugaskan ke petugas.',
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            )
          else
            for (int i = 0; i < urutan.length && i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${i + 1}. ${urutan[i].key}',
                        style: SaberTypography.bodyMd.copyWith(
                          color: SaberColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${urutan[i].value} tuntas',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textVariant,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
