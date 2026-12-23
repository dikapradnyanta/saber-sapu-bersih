import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'header_lewati.dart';
import 'teks_onboarding.dart';

/// Halaman 1: bagian atas putih berisi ilustrasi, bagian bawah hijau berisi teks.
class HalamanSatu extends StatelessWidget {
  const HalamanSatu({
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
          child: Column(
            children: [
              HeaderLewati(onLewati: onLewati),
              Expanded(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: const SaberIllustrationView(SaberIllustration.lapor),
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      dots,
                      SaberRoundArrowButton(onPressed: onLanjut),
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
