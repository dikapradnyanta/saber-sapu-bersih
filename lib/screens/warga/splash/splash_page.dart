import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';

/// Layar pembuka SaBer: logo, nama, dan tagline di atas latar hijau tua.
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
        return;
      }
      // Sesi yang masih hidup langsung ke layar sesuai peran.
      final Profile? pengguna = SaberScope.of(context).penggunaSaatIni;
      if (kIsWeb) {
        // Build web hanya dipakai untuk panel admin.
        Navigator.of(context).pushReplacementNamed(
          pengguna != null && pengguna.role == UserRole.admin
              ? SaberRoutes.admin
              : SaberRoutes.adminLogin,
        );
        return;
      }
      Navigator.of(context).pushReplacementNamed(
        pengguna == null ? '/onboarding' : ruteUntukPeran(pengguna.role),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.primaryDark,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/img/saber_splash_bg.jpg',
              fit: BoxFit.cover,
              alignment: const Alignment(0, 0.25),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    SaberColors.primaryDark.withValues(alpha: 0.60),
                    const Color(0xFF111814).withValues(alpha: 0.30),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.45, 0.85],
                ),
              ),
            ),
          ),
          SafeArea(
            child: SizedBox.expand(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: SaberSpacing.pageMargin,
                  vertical: SaberSpacing.xxl,
                ),
                child: Column(
                  children: [
                    const Spacer(flex: 1),
                    Image.asset(
                      'assets/img/saber_icon_white.png',
                      width: 96,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    Text(
                      'SaBer',
                      style: SaberTypography.displayLg.copyWith(
                        color: SaberColors.onPrimary,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.xs),
                    Text(
                      'Sapu Bersih Sampah Liar',
                      style: SaberTypography.bodyMd.copyWith(
                        color: SaberColors.onPrimary.withValues(alpha: 0.92),
                      ),
                    ),
                    const Spacer(flex: 4),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

