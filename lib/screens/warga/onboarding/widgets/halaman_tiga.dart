import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'header_hitung.dart';
import 'teks_onboarding.dart';

/// Halaman 3: seperti halaman 1, tapi bagian bawah memakai tombol "Mulai sekarang".
class HalamanTiga extends StatelessWidget {
  const HalamanTiga({
    super.key,
    required this.judul,
    required this.deskripsi,
    required this.dots,
    required this.onMulai,
  });

  final String judul;
  final String deskripsi;
  final Widget dots;
  final VoidCallback onMulai;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Column(
            children: [
              const HeaderHitung(),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: const SaberIllustrationView(SaberIllustration.poin),
                ),
              ),
            ],
          ),
        ),
        const SaberWaveDivider(
          bottomColor: SaberColors.primaryDark,
          wave: SaberWave.immutable,
        ),
        Expanded(
          flex: 4,
          child: ColoredBox(
            color: SaberColors.primaryDark,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                SaberSpacing.pageMargin,
                SaberSpacing.xl,
                SaberSpacing.pageMargin,
                SaberSpacing.xl,
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: TeksOnboarding(judul: judul, deskripsi: deskripsi),
                    ),
                  ),
                  Column(
                    children: [
                      dots,
                      const SizedBox(height: SaberSpacing.xl),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: onMulai,
                          style: FilledButton.styleFrom(
                            backgroundColor: SaberColors.surface,
                            foregroundColor: SaberColors.primaryDark,
                            shape: const StadiumBorder(),
                            textStyle: SaberTypography.labelLg,
                          ),
                          child: const Text('Mulai sekarang'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
