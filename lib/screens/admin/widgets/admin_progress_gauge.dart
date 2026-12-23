import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Lingkaran progres, dipakai untuk "Progres Penanganan".
class AdminProgressGauge extends StatelessWidget {
  const AdminProgressGauge({super.key, required this.nilai, this.label});

  /// Persen 0..100.
  final double nilai;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      width: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 140,
            width: 220,
            child: CustomPaint(
              painter: _GaugePainter(nilai.clamp(0, 100) / 100),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${nilai.round()}%',
                style: SaberTypography.headlineLg.copyWith(
                  color: SaberColors.primaryDark,
                ),
              ),
              if (label != null)
                Text(
                  label!,
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.nilai);

  final double nilai;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Rect.fromLTWH(10, 10, size.width - 20, size.height * 2 - 20);
    final Paint track = Paint()
      ..color = SaberColors.primaryTint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;
    final Paint isi = Paint()
      ..color = SaberColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, 3.14159, 3.14159, false, track);
    canvas.drawArc(rect, 3.14159, 3.14159 * nilai, false, isi);
  }

  @override
  bool shouldRepaint(_GaugePainter oldDelegate) => oldDelegate.nilai != nilai;
}
