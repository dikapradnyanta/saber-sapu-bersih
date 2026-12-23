import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Kepala halaman hijau tua dengan isi di tengah.
class SaberPageHeader extends StatelessWidget {
  const SaberPageHeader({
    super.key,
    required this.judul,
    this.subjudul,
    this.leading,
    this.trailing,
    this.mono = false,
  });

  final String judul;
  final String? subjudul;
  final Widget? leading;
  final Widget? trailing;

  /// Gunakan gaya monospace untuk subjudul, contoh nomor tiket.
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(
            child: SaberHeaderBackground(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: SaberSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        judul,
                        style: SaberTypography.titleLg.copyWith(color: SaberColors.onPrimary),
                      ),
                      if (subjudul != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subjudul!,
                          style: (mono
                                  ? SaberTypography.monoMd
                                  : SaberTypography.labelSm)
                              .copyWith(color: SaberColors.onPrimary),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol bulat translucent di atas header hijau.
class SaberHeaderIconButton extends StatelessWidget {
  const SaberHeaderIconButton({super.key, required this.ikon, required this.onPressed});

  final IconData ikon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SaberColors.surface.withValues(alpha: 0.15),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(ikon, size: 20, color: SaberColors.onPrimary),
        ),
      ),
    );
  }
}

/// Latar header gelap memakai foto dedaunan tropis SaBer.
///
/// Scrim mengikuti desain Stitch: header pendek (pilih peran, masuk, daftar)
/// memakai 0.55, header tinggi (beranda, form, riwayat, detail) memakai 0.80.
class SaberHeaderBackground extends StatelessWidget {
  const SaberHeaderBackground({super.key, this.scrim = 0.8});

  /// Ketebalan lapisan gelap di atas foto dedaunan.
  final double scrim;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/img/saber_splash_leaf_bg.jpg',
          fit: BoxFit.cover,
        ),
        ColoredBox(
          color: SaberColors.primaryDark.withValues(alpha: scrim),
        ),
      ],
    );
  }
}
