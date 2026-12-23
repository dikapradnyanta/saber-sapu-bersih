import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Kepala halaman status pengajuan.
class HeaderStatus extends StatelessWidget {
  const HeaderStatus({super.key, required this.back});

  final VoidCallback back;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(child: SaberHeaderBackground(scrim: 0.55)),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SaberWaveEdge(
              color: SaberColors.surface,
              wave: SaberWave.tipis,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
            ),
            child: Row(
              children: [
                Material(
                  color: SaberColors.surface.withValues(alpha: 0.9),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: back,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.chevron_left,
                        size: 20,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: SaberSpacing.md),
                Text(
                  'Status Pengajuan',
                  style: SaberTypography.titleLg.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.onPrimary,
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
