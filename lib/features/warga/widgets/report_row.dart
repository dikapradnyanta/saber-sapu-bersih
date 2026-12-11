import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/status_style.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';

/// Baris laporan, dipakai di Beranda dan Riwayat.
///
/// Mengikuti baris Stitch: foto kecil di kiri, judul jalan, waktu, dan status.
class SaberReportRow extends StatelessWidget {
  const SaberReportRow({
    super.key,
    required this.laporan,
    this.onTap,
    this.denganChevron = false,
  });

  final Report laporan;
  final VoidCallback? onTap;

  /// Tampilkan tombol panah di kanan, seperti di layar Riwayat.
  final bool denganChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
        child: Row(
          children: [
            const SaberPhotoPlaceholder(),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    laporan.alamat ?? laporan.keterangan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SaberTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SaberColors.textPrimary,
                    ),
                  ),
                  Text(
                    formatTanggalJam(laporan.dibuatPada),
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                  Text(
                    statusHint(laporan.status),
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.secondary,
                    ),
                  ),
                ],
              ),
            ),
            if (denganChevron)
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: SaberColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(SaberRadius.sm),
                  border: Border.all(color: SaberColors.primaryTint),
                ),
                child: const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: SaberColors.primaryDark,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
