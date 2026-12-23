import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'baris_struk.dart';

/// Kartu struk laporan yang baru dibuat.
class KartuStruk extends StatelessWidget {
  const KartuStruk({super.key, required this.nomorTiket});

  final String nomorTiket;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x141F2937), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SaberSpacing.lg,
              vertical: SaberSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: SaberColors.surfaceContainer,
              border: Border(bottom: BorderSide(color: SaberColors.border)),
              borderRadius: BorderRadius.vertical(top: Radius.circular(SaberRadius.lg)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long,
                      size: 18,
                      color: SaberColors.primaryDark,
                    ),
                    const SizedBox(width: SaberSpacing.sm),
                    Text(
                      'Nomor Tiket',
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  nomorTiket,
                  style: SaberTypography.monoMd.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.lg),
            child: Column(
              children: const [
                BarisStruk(judul: 'Lokasi', nilai: 'Jl. Tukad Yeh Aya No. 42'),
                BarisStruk(judul: 'Jenis Sampah', nilai: 'Rumah Tangga'),
                BarisStruk(judul: 'Estimasi Poin', nilai: '+10 poin saat tuntas'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
