import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Kepala halaman sukses dengan latar hijau.
class HeroTerkirim extends StatelessWidget {
  const HeroTerkirim({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(child: SaberHeaderBackground()),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SaberWaveEdge(
              color: SaberColors.surface,
              wave: SaberWave.rendah,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: SaberColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x291F2937),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 32,
                    color: SaberColors.primaryDark,
                  ),
                ),
                const SizedBox(height: SaberSpacing.md),
                Text(
                  'Laporan Berhasil Terkirim',
                  textAlign: TextAlign.center,
                  style: SaberTypography.headlineLg.copyWith(
                    color: SaberColors.onPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 290),
                  child: Text(
                    'Terima kasih! Petugas lapangan terdekat akan segera menindaklanjuti titik ini.',
                    textAlign: TextAlign.center,
                    style: SaberTypography.bodyMd.copyWith(
                      color: SaberColors.onPrimary,
                    ),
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
