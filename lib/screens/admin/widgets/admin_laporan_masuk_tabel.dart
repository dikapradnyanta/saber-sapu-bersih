import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/overdue.dart';
import 'package:saber/screens/admin/admin_stats.dart';
import 'admin_card.dart';
import 'admin_chip.dart';
import 'admin_table.dart';

/// Tabel daftar laporan di halaman laporan masuk.
class LaporanMasukTabel extends StatelessWidget {
  const LaporanMasukTabel({
    super.key,
    required this.laporan,
    required this.terpilih,
    required this.onPilih,
  });

  final List<Report> laporan;
  final String? terpilih;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AdminTableHead(judul: ['Lokasi & Kode', 'Status', 'Petugas']),
          if (laporan.isEmpty)
            Padding(
              padding: const EdgeInsets.all(SaberSpacing.xl),
              child: Text(
                'Tidak ada laporan pada filter ini.',
                style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
              ),
            )
          else
            for (final Report r in laporan.take(50))
              AdminTableRow(
                sel: r.id == terpilih,
                onTap: () => onPilih(r.id),
                judul: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.alamat ?? r.keterangan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SaberTypography.titleMd.copyWith(
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${nomorTiket(r.id)} · ${boroughDariTitik(r.lat, r.lon)} · ${formatWaktuRelatif(r.dibuatPada)}',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textVariant,
                      ),
                    ),
                  ],
                ),
                kolom: [
                  AdminChip(
                    label: isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status)
                        ? 'Terlambat'
                        : statusLabel(r.status),
                    warna: isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status)
                        ? SaberColors.statusTerlambat
                        : statusColor(r.status),
                    ikon: Icons.schedule,
                  ),
                  Text(
                    r.petugasId == null ? 'Belum ada' : 'Ditugaskan',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${laporan.length.clamp(0, 50)} dari ${laporan.length} laporan',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
