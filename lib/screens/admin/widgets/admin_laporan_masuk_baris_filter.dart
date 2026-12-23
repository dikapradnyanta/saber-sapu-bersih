import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/screens/admin/admin_stats.dart';

/// Baris filter status dan kecamatan di halaman laporan masuk.
class LaporanMasukBarisFilter extends StatelessWidget {
  const LaporanMasukBarisFilter({
    super.key,
    required this.filter,
    required this.borough,
    required this.laporan,
    required this.onFilter,
    required this.onBorough,
  });

  final String filter;
  final String borough;
  final List<Report> laporan;
  final ValueChanged<String> onFilter;
  final ValueChanged<String> onBorough;

  @override
  Widget build(BuildContext context) {
    final int perlu = laporan
        .where((Report r) =>
            r.status == ReportStatus.dilaporkan ||
            r.status == ReportStatus.diverifikasi)
        .length;
    final int diproses =
        laporan.where((Report r) => r.status == ReportStatus.diangkut).length;
    final int selesai =
        laporan.where((Report r) => r.status == ReportStatus.selesai).length;

    final List<(String, int)> tabs = [
      ('Semua', laporan.length),
      ('Perlu Tindakan', perlu),
      ('Diproses', diproses),
      ('Selesai', selesai),
    ];

    return Wrap(
      spacing: SaberSpacing.md,
      runSpacing: SaberSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (String label, int jumlah) in tabs)
          ChoiceChip(
            label: Text('$label ($jumlah)'),
            selected: filter == label,
            onSelected: (_) => onFilter(label),
          ),
        DropdownButton<String>(
          value: borough,
          underline: const SizedBox.shrink(),
          borderRadius: BorderRadius.circular(SaberRadius.sm),
          items: [
            'Semua Kecamatan',
            ...boroughDenpasar,
          ]
              .map((String b) => DropdownMenuItem<String>(value: b, child: Text(b)))
              .toList(),
          onChanged: (String? v) {
            if (v != null) onBorough(v);
          },
        ),
      ],
    );
  }
}
