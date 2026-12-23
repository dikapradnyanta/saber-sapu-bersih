import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';

/// Tiga tahap verifikasi dengan tanda sudah, sedang, atau belum.
class TahapVerifikasi extends StatelessWidget {
  const TahapVerifikasi({super.key, required this.status});

  final PengajuanStatus status;

  @override
  Widget build(BuildContext context) {
    final List<String> tahap = const [
      'Berkas & identitas diterima',
      'Pemeriksaan oleh Admin DLHK',
      'Akses Petugas diaktifkan',
    ];

    // Tahap yang sudah selesai, tahap yang sedang berjalan, dan sisanya.
    final int selesai = switch (status) {
      PengajuanStatus.menunggu => 1,
      PengajuanStatus.disetujui => 3,
      PengajuanStatus.ditolak => 1,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(tahap.length, (int i) {
        final bool sudah = i < selesai;
        final bool sedang = i == selesai && selesai < tahap.length;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sudah
                        ? SaberColors.primary
                        : sedang
                            ? SaberColors.primaryTint
                            : SaberColors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: sudah
                          ? SaberColors.primary
                          : sedang
                              ? SaberColors.primary
                              : SaberColors.border,
                    ),
                  ),
                  child: Icon(
                    sudah ? Icons.check : Icons.more_horiz,
                    size: 14,
                    color: sudah
                        ? SaberColors.onPrimary
                        : sedang
                            ? SaberColors.primaryDark
                            : SaberColors.textSecondary,
                  ),
                ),
                if (i < tahap.length - 1)
                  Container(
                    width: 2,
                    height: 22,
                    color: sudah ? SaberColors.primary : SaberColors.border,
                  ),
              ],
            ),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  tahap[i],
                  style: SaberTypography.bodyMd.copyWith(
                    fontWeight: sedang ? FontWeight.w600 : FontWeight.w400,
                    color: sudah
                        ? SaberColors.textPrimary
                        : sedang
                            ? SaberColors.primaryDark
                            : SaberColors.textVariant,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
