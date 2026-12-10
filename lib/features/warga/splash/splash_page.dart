import 'package:flutter/material.dart';

import '../../../core/theme.dart';

/// Layar pembuka Saber: logo, nama, dan tagline di atas latar hijau tua.
class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.onSelesai});

  /// Dipanggil setelah splash selesai. Kalau null, aplikasi memakai rute default.
  final VoidCallback? onSelesai;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      if (widget.onSelesai != null) {
        widget.onSelesai!();
      } else {
        Navigator.of(context).pushReplacementNamed('/onboarding');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.primaryDark,
      body: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _HillsPainter()),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.pageMargin),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: SaberColors.surface,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.eco, size: 48, color: SaberColors.primary),
                  ),
                  const SizedBox(height: SaberSpacing.xl),
                  Text(
                    'Saber',
                    style: SaberTypography.displayLg.copyWith(color: SaberColors.onPrimary),
                  ),
                  const SizedBox(height: SaberSpacing.sm),
                  Text(
                    'Sapu Bersih Sampah Liar',
                    style: SaberTypography.bodyMd.copyWith(color: SaberColors.onPrimary),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bukit siluet di bagian bawah splash.
class _HillsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..color = SaberColors.primary.withValues(alpha: 0.35);

    final Path kiri = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.78)
      ..quadraticBezierTo(size.width * 0.22, size.height * 0.66, size.width * 0.45, size.height * 0.8)
      ..lineTo(size.width * 0.45, size.height)
      ..close();
    canvas.drawPath(kiri, paint);

    final Paint kanan = Paint()..color = SaberColors.surface.withValues(alpha: 0.12);
    final Path kananPath = Path()
      ..moveTo(size.width * 0.4, size.height)
      ..lineTo(size.width * 0.4, size.height * 0.86)
      ..quadraticBezierTo(size.width * 0.72, size.height * 0.74, size.width, size.height * 0.86)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(kananPath, kanan);
  }

  @override
  bool shouldRepaint(_HillsPainter oldDelegate) => false;
}
