import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'header_lewati.dart';
import 'teks_onboarding.dart';

/// Halaman 2: bagian atas teal berisi teks, bagian bawah putih berisi ilustrasi.
class HalamanDua extends StatelessWidget {
  const HalamanDua({
    super.key,
    required this.judul,
    required this.deskripsi,
    required this.dots,
    required this.onLewati,
    required this.onLanjut,
  });

  final String judul;
  final String deskripsi;
  final Widget dots;
  final VoidCallback onLewati;
  final VoidCallback onLanjut;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: ColoredBox(
            color: SaberColors.secondary,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.pageMargin),
              child: Column(
                children: [
                  HeaderLewati(onLewati: onLewati, color: SaberColors.onPrimary),
                  const Spacer(),
                  TeksOnboarding(
                    judul: judul,
                    deskripsi: deskripsi,
                    centered: true,
                  ),
                  const SizedBox(height: SaberSpacing.xl),
                ],
              ),
            ),
          ),
        ),
        const SaberWaveDivider(
          bottomColor: SaberColors.secondary,
          wave: SaberWave.turun,
        ),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Center(child: SaberIllustrationView(SaberIllustration.status)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    dots,
                    SaberRoundArrowButton(
                      onPressed: onLanjut,
                      background: SaberColors.secondary,
                      foreground: SaberColors.onPrimary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
