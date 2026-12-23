import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:saber/core/theme.dart';

/// Panel hijau kiri: logo SaBer Admin, pernyataan utama, dan catatan akses.
class LoginPanelBrand extends StatelessWidget {
  const LoginPanelBrand({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SaberColors.primaryDark,
      padding: const EdgeInsets.all(SaberSpacing.xxl),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.12,
              child: SvgPicture.asset(
                'assets/img/saber_splash_botanical.svg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Image.asset(
                    'assets/img/saber_icon_white.png',
                    width: 40,
                    height: 40,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: SaberSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SaBer Admin',
                        style: SaberTypography.titleLg.copyWith(
                          color: SaberColors.onPrimary,
                        ),
                      ),
                      Text(
                        'Sapu Bersih Sampah Liar',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.onPrimary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: SaberSpacing.xxl),
              Text(
                'Panel Kendali Kebersihan Wilayah',
                style: SaberTypography.displayLg.copyWith(
                  color: SaberColors.onPrimary,
                ),
              ),
              const SizedBox(height: SaberSpacing.md),
              SizedBox(
                width: 420,
                child: Text(
                  'Pantau laporan warga, verifikasi pengajuan petugas lapangan, '
                  'dan kelola kode undangan dalam satu dashboard terpadu.',
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ),
              const SizedBox(height: SaberSpacing.xxl),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: SaberColors.onPrimary,
                  ),
                  const SizedBox(width: SaberSpacing.sm),
                  Text(
                    'Akses khusus operator DLHK & admin terdaftar',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
