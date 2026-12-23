import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'daftar_thumbnail_laporan.dart';

/// Kartu laporan di daftar laporan petugas.
class KartuLaporanPetugas extends StatelessWidget {
  const KartuLaporanPetugas({
    super.key,
    required this.laporan,
    this.onTap,
  });

  final Report laporan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String judul = (laporan.alamat != null && laporan.alamat!.trim().isNotEmpty)
        ? laporan.alamat!.trim()
        : (laporan.keterangan.trim().isNotEmpty
            ? laporan.keterangan.trim()
            : 'Tanpa keterangan');
    final bool adaAlamatDanKeterangan =
        laporan.alamat != null &&
        laporan.alamat!.trim().isNotEmpty &&
        laporan.keterangan.trim().isNotEmpty;

    return Material(
      color: SaberColors.surface,
      borderRadius: BorderRadius.circular(SaberRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        child: Container(
          padding: const EdgeInsets.all(SaberSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SaberRadius.md),
            border: Border.all(color: SaberColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ThumbnailLaporan(fotoUrl: laporan.fotoUrl),
              const SizedBox(width: SaberSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SaberStatusBadge(
                          label: statusLabel(laporan.status),
                          color: statusColor(laporan.status),
                        ),
                        const Spacer(),
                        Text(
                          nomorTiket(laporan.id),
                          style: SaberTypography.monoMd.copyWith(
                            fontSize: 12,
                            color: SaberColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Text(
                      judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    if (adaAlamatDanKeterangan) ...[
                      const SizedBox(height: 2),
                      Text(
                        laporan.keterangan.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SaberTypography.bodyMd.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: SaberSpacing.xs),
                    Text(
                      '${formatTanggalJam(laporan.dibuatPada)} · ${formatWaktuRelatif(laporan.dibuatPada)}',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SaberSpacing.xs),
              const Padding(
                padding: EdgeInsets.only(top: SaberSpacing.lg),
                child: Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: SaberColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
