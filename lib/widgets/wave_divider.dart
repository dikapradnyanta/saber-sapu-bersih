import 'package:flutter/material.dart';

import 'wave.dart';

/// Pemisah gelombang antara dua bagian layar.
///
/// Sepadan dengan Stitch: bentuk gelombang digambar memakai warna bagian
/// bawah, dan bagian atasnya dibiarkan transparan supaya bagian sebelumnya
/// tetap terlihat.
class SaberWaveDivider extends StatelessWidget {
  const SaberWaveDivider({
    super.key,
    required this.bottomColor,
    required this.wave,
    this.height,
  });

  /// Warna bentuk gelombang, sama dengan warna bagian bawah.
  final Color bottomColor;
  final SaberWave wave;

  /// Tinggi gelombang. Kalau null, mengikuti viewBox aslinya.
  final double? height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height ?? wave.viewHeight,
      child: CustomPaint(
        painter: _WavePainter(
          bottomColor: bottomColor,
          wave: wave,
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.bottomColor,
    required this.wave,
  });

  final Color bottomColor;
  final SaberWave wave;

  @override
  void paint(Canvas canvas, Size size) {
    // Path Stitch memakai viewBox 390 x N, jadi diskalakan ke ukuran widget.
    final double sx = size.width / 390;
    final double sy = size.height / wave.viewHeight;
    canvas.save();
    canvas.scale(sx, sy);

    final Path bentuk = parseSaberWavePath(wave.path);
    canvas.drawPath(bentuk, Paint()..color = bottomColor);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.bottomColor != bottomColor || oldDelegate.wave != wave;
}
