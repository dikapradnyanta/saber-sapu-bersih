import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Kepala halaman auth: emblem SaBer di atas latar hijau tua bergelombang.
class HeaderAuth extends StatelessWidget {
  const HeaderAuth({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(
            child: SaberHeaderBackground(scrim: 0.55),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SaberWaveEdge(
              color: SaberColors.surface,
              wave: SaberWave.naikHalus,
            ),
          ),
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: SaberColors.surface,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/img/saber_icon.png',
                width: 40,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: SaberSpacing.xl,
            left: SaberSpacing.pageMargin,
            child: Material(
              color: SaberColors.surface.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).maybePop(),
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
          ),
        ],
      ),
    );
  }
}
