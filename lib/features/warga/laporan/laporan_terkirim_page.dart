import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';

/// Layar berhasil setelah laporan dikirim.
class LaporanTerkirimPage extends StatelessWidget {
  const LaporanTerkirimPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(SaberSpacing.pageMargin),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  color: SaberColors.primaryTint,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, size: 48, color: SaberColors.primary),
              ),
              const SizedBox(height: SaberSpacing.xl),
              Text(
                'Laporan Terkirim',
                style: SaberTypography.headlineLg.copyWith(color: SaberColors.primaryDark),
              ),
              const SizedBox(height: SaberSpacing.sm),
              Text(
                'Laporan kamu sudah diterima petugas. Pantau statusnya di menu Laporan.',
                textAlign: TextAlign.center,
                style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
              ),
              const SizedBox(height: SaberSpacing.xxl),
              SaberPrimaryButton(
                label: 'Lihat Riwayat Laporan',
                onPressed: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: SaberSpacing.md),
              SaberPrimaryButton(
                label: 'Kembali ke Beranda',
                onPressed: () =>
                    Navigator.of(context).pushNamedAndRemoveUntil('/', (Route<dynamic> _) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
