import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';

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
          const Positioned.fill(
            child: SaberHeaderBackground(),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: SaberSpacing.pageMargin,
                vertical: SaberSpacing.xxl,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Saber',
                    style: SaberTypography.displayLg.copyWith(
                      color: SaberColors.onPrimary,
                    ),
                  ),
                  const SizedBox(height: SaberSpacing.xs),
                  Text(
                    'Sapu Bersih Sampah Liar',
                    style: SaberTypography.bodyMd.copyWith(
                      color: SaberColors.onPrimary,
                    ),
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

