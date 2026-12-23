import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'kartu_angka.dart';

/// Tiga kartu ringkasan: laporan, poin, dan peringkat.
class RingkasanKontribusi extends StatelessWidget {
  const RingkasanKontribusi({
    super.key,
    required this.jumlahLaporan,
    required this.poin,
    required this.peringkat,
  });

  final int jumlahLaporan;
  final int poin;
  final int? peringkat;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: KartuAngka(
            nilai: '$jumlahLaporan',
            label: 'Laporan',
            latar: SaberColors.primaryDark,
            teks: SaberColors.onPrimary,
          ),
        ),
        const SizedBox(width: SaberSpacing.sm),
        Expanded(
          child: KartuAngka(
            nilai: '$poin',
            label: 'Poin',
            latar: SaberColors.secondary,
            teks: SaberColors.onPrimary,
          ),
        ),
        const SizedBox(width: SaberSpacing.sm),
        Expanded(
          child: KartuAngka(
            nilai: peringkat == null ? '-' : '#$peringkat',
            label: 'Peringkat',
            latar: SaberColors.primaryTint,
            teks: SaberColors.primaryDark,
            garis: true,
          ),
        ),
      ],
    );
  }
}
