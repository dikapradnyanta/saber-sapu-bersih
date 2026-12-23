import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Ilustrasi datar SaBer dari aset SVG.
enum SaberIllustration { lapor, status, poin }

class SaberIllustrationView extends StatelessWidget {
  const SaberIllustrationView(this.variant, {super.key, this.width = 220});

  final SaberIllustration variant;
  final double width;

  String get _assetPath => switch (variant) {
        SaberIllustration.lapor => 'assets/img/saber_onboard_report.svg',
        SaberIllustration.status => 'assets/img/saber_onboard_track.svg',
        SaberIllustration.poin => 'assets/img/saber_onboard_points.svg',
      };

  @override
  Widget build(BuildContext context) {
    // Aset SVG memakai viewBox 400x340, jadi tingginya mengikuti rasio itu.
    return SizedBox(
      width: width,
      height: width * 340 / 400,
      child: SvgPicture.asset(
        _assetPath,
        fit: BoxFit.contain,
      ),
    );
  }
}
