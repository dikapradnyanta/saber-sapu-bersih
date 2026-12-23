import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/overdue.dart';
import 'admin_buttons.dart';
import 'admin_card.dart';
import 'admin_chip.dart';

/// Detail satu titik eskalasi di panel admin.
class EskalasiDetailTitik extends StatelessWidget {
  const EskalasiDetailTitik({super.key, required this.laporan});

  final Report? laporan;

  @override
  Widget build(BuildContext context) {
    final Report? r = laporan;
    if (r == null) {
      return const AdminCard(child: Text('Belum ada titik yang perlu eskalasi.'));
    }
    final DateTime now = DateTime.now();
    final Duration usia = now.difference(r.dibuatPada);
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  nomorTiket(r.id),
                  style: SaberTypography.monoMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              AdminChip(
                label: '${usia.inHours} jam',
                warna: isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status)
                    ? SaberColors.statusTerlambat
                    : statusColor(r.status),
                ikon: Icons.schedule,
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.md),
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SaberColors.surfaceContainer,
              borderRadius: BorderRadius.circular(SaberRadius.sm),
              border: Border.all(color: SaberColors.border),
            ),
            child: const Center(
              child: Icon(
                Icons.photo_camera_back_outlined,
                size: 34,
                color: SaberColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            r.alamat ?? r.keterangan,
            style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
          ),
          Text(
            r.keterangan,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: 6),
          Text(
            '${r.lat.toStringAsFixed(4)}, ${r.lon.toStringAsFixed(4)}',
            style: SaberTypography.monoMd.copyWith(color: SaberColors.textSecondary),
          ),
          const SizedBox(height: SaberSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: AdminPrimaryButton(
              label: 'Tugaskan Petugas',
              ikon: Icons.send,
              onPressed: () {},
            ),
          ),
          const SizedBox(height: SaberSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: AdminOutlineButton(
              label: 'Lihat Detail Laporan',
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}
