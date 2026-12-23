import 'package:flutter/material.dart';

import 'wave.dart';

/// Tepi gelombang untuk header.
///
/// Lapisan ini diletakkan di atas header berwarna, sehingga tepi bawah
/// header terlihat melengkung seperti desain Stitch. Bentuknya memakai path
/// gelombang Stitch apa adanya.
class SaberWaveEdge extends StatelessWidget {
  const SaberWaveEdge({
    super.key,
    required this.color,
    required this.wave,
  });

  final Color color;
  final SaberWave wave;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: wave.viewHeight,
      child: CustomPaint(
        painter: _WaveEdgePainter(color: color, wave: wave),
      ),
    );
  }
}

class _WaveEdgePainter extends CustomPainter {
  const _WaveEdgePainter({required this.color, required this.wave});

  final Color color;
  final SaberWave wave;

  @override
  void paint(Canvas canvas, Size size) {
    final double sx = size.width / 390;
    final double sy = size.height / wave.viewHeight;
    canvas.save();
    canvas.scale(sx, sy);

    final Path bentuk = parseSaberWavePath(wave.path);
    canvas.drawPath(bentuk, Paint()..color = color);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_WaveEdgePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.wave != wave;
}
