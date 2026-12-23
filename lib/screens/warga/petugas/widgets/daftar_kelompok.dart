import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'baris_notifikasi.dart';
import 'judul_kelompok.dart';

/// Notifikasi dikelompokkan per periode: hari ini, minggu ini, dan lebih lama.
class DaftarKelompok extends StatelessWidget {
  const DaftarKelompok({super.key, required this.notifikasi});

  final List<Notifikasi> notifikasi;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    final DateTime hariIni = DateTime(now.year, now.month, now.day);

    final List<Notifikasi> hari = notifikasi
        .where((Notifikasi n) => !n.waktu.isBefore(hariIni))
        .toList();
    final List<Notifikasi> minggu = notifikasi
        .where(
          (Notifikasi n) =>
              n.waktu.isBefore(hariIni) &&
              n.waktu.isAfter(hariIni.subtract(const Duration(days: 7))),
        )
        .toList();
    final List<Notifikasi> lama = notifikasi
        .where((Notifikasi n) => !n.waktu.isAfter(hariIni.subtract(const Duration(days: 7))))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.lg,
        SaberSpacing.pageMargin,
        SaberSpacing.xl,
      ),
      children: [
        if (hari.isNotEmpty) ...[
          JudulKelompok(judul: 'Hari ini'),
          ...hari.map((Notifikasi n) => BarisNotifikasi(notifikasi: n)),
        ],
        if (minggu.isNotEmpty) ...[
          const SizedBox(height: SaberSpacing.lg),
          JudulKelompok(judul: 'Minggu ini'),
          ...minggu.map((Notifikasi n) => BarisNotifikasi(notifikasi: n)),
        ],
        if (lama.isNotEmpty) ...[
          const SizedBox(height: SaberSpacing.lg),
          JudulKelompok(judul: 'Lebih lama'),
          ...lama.map((Notifikasi n) => BarisNotifikasi(notifikasi: n)),
        ],
      ],
    );
  }
}
