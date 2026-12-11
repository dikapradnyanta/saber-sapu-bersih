import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'theme.dart';

/// Tombol utama Saber: hijau, lebar penuh, radius pil.
class SaberPrimaryButton extends StatelessWidget {
  const SaberPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: SaberColors.primary,
          disabledBackgroundColor: SaberColors.disabled,
          shape: const StadiumBorder(),
          textStyle: SaberTypography.labelLg,
        ),
        child: icon == null
            ? Text(label)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20, color: SaberColors.onPrimary),
                  const SizedBox(width: SaberSpacing.sm),
                  Text(label, style: SaberTypography.labelLg.copyWith(color: SaberColors.onPrimary)),
                ],
              ),
      ),
    );
  }
}

/// Tombol bulat "lanjut": lingkaran putih dengan panah.
class SaberRoundArrowButton extends StatelessWidget {
  const SaberRoundArrowButton({super.key, required this.onPressed, this.background = SaberColors.surface, this.foreground = SaberColors.primaryDark});

  final VoidCallback onPressed;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Icon(Icons.arrow_forward, size: 22, color: foreground),
        ),
      ),
    );
  }
}

/// Logo Saber di pojok kiri atas: ikon truk + nama aplikasi.
class SaberBrandMark extends StatelessWidget {
  const SaberBrandMark({super.key, this.color = SaberColors.primaryDark, this.size = 24});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    // Latar gelap memakai versi putih; latar terang memakai versi berwarna.
    final String asset = color == SaberColors.onPrimary
        ? 'assets/img/saber_logo_white.svg'
        : 'assets/img/saber_logo.svg';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(asset, height: size, fit: BoxFit.contain),
        const SizedBox(width: SaberSpacing.sm),
        Text('Saber', style: SaberTypography.titleMd.copyWith(fontWeight: FontWeight.w600, color: color)),
      ],
    );
  }
}

/// Indikator halaman onboarding.
class SaberPageDots extends StatelessWidget {
  const SaberPageDots({
    super.key,
    required this.count,
    required this.activeIndex,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int count;
  final int activeIndex;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (int i) {
        final bool aktif = i == activeIndex;
        return Container(
          width: aktif ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.only(right: SaberSpacing.sm),
          decoration: BoxDecoration(
            color: aktif ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

/// Bentuk gelombang yang dipakai di desain Stitch.
///
/// Path-nya diambil apa adanya dari SVG Stitch supaya lekukan gelombang di
/// aplikasi sama persis dengan desain, bukan digambar ulang.
enum SaberWave {
  /// Gelombang penuh: hijaumeet di bawah, dipakai onboarding 1 dan 3.
  immutable('M0 32C85 4 135 72 215 44C285 20 335 66 390 36V80H0V32Z'),

  /// Gelombang terbalik: warna atas turun ke bawah, dipakai onboarding 2.
  turun('M0 0H390V28C335 58 280 -2 215 32C140 72 75 4 0 36V0Z'),

  /// Gelombang naik lembut, dipakai tepi bawah header auth.
  naikHalus('M0 18C120 0 260 18 390 42V64H0V18Z'),

  /// Gelombang turun lembut, dipakai tepi bawah header daftar.
  turunHalus('M0 42C120 62 260 44 390 22V64H0V42Z'),

  /// Gelombang tipis, dipakai tepi bawah header pilih peran.
  tipis('M0 34C115 58 255 44 390 18V64H0V34Z'),

  /// Gelombang tipis miring, dipakai tepi bawah header lupa sandi.
  tipisMiring('M0 28C115 52 255 38 390 14V56H0V28Z'),

  /// Gelombang rendah, dipakai tepi bawah layar laporan terkirim.
  rendah('M0 24C95 4 215 42 390 14L390 42L0 42Z');

  const SaberWave(this.path);

  /// Path SVG dalam viewBox 390 x tinggiWave.
  final String path;

  /// Tinggi viewBox untuk gelombang ini.
  double get viewHeight => switch (this) {
        SaberWave.immutable || SaberWave.turun => 80,
        SaberWave.rendah => 42,
        SaberWave.tipisMiring => 56,
        _ => 64,
      };
}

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

/// Ubah path SVG Stitch (perintah M, C, V, H, L, Z) jadi [Path] Flutter.
///
/// Path Stitch ditulis rapat, misalnya `M0 32C85 4`, jadi tokenizing memakai
/// regex yang memisahkan perintah dari angkanya.
Path parseSaberWavePath(String d) {
  final Path path = Path();
  final List<String> token = RegExp(
    r'[A-Za-z]|-?\d*\.?\d+',
  ).allMatches(d.replaceAll(',', ' ')).map((RegExpMatch m) => m[0]!).toList();

  double cx = 0;
  double cy = 0;
  int i = 0;
  while (i < token.length) {
    final String cmd = token[i++];
    switch (cmd) {
      case 'M':
        cx = double.parse(token[i++]);
        cy = double.parse(token[i++]);
        path.moveTo(cx, cy);
      case 'C':
        final double x1 = double.parse(token[i++]);
        final double y1 = double.parse(token[i++]);
        final double x2 = double.parse(token[i++]);
        final double y2 = double.parse(token[i++]);
        final double x = double.parse(token[i++]);
        final double y = double.parse(token[i++]);
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x;
        cy = y;
      case 'V':
        cy = double.parse(token[i++]);
        path.lineTo(cx, cy);
      case 'H':
        cx = double.parse(token[i++]);
        path.lineTo(cx, cy);
      case 'L':
        cx = double.parse(token[i++]);
        cy = double.parse(token[i++]);
        path.lineTo(cx, cy);
      case 'Z':
        path.close();
    }
  }
  return path;
}

/// Thumbnail laporan.
///
/// Stitch memakai foto unggahan untuk baris daftar dan kartu detail. Aset
/// foto laporan belum ada, jadi dipakai ilustrasi SVG sebagai pengganti.
/// Foto asli akan menggantikan ini setelah bucket Storage siap.
class SaberPhotoPlaceholder extends StatelessWidget {
  const SaberPhotoPlaceholder({
    super.key,
    this.size = 56,
    this.ikon,
    this.assetPath = 'assets/img/saber_svc_report.svg',
  });

  final double size;
  final IconData? ikon;

  /// Ilustrasi SVG yang dipakai sebagai pengganti foto unggahan.
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    if (ikon == null) {
      return SizedBox(
        width: size,
        height: size,
        child: SvgPicture.asset(
          assetPath,
          fit: BoxFit.contain,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.sm),
        border: Border.all(color: SaberColors.border),
      ),
      child: Icon(ikon!, size: size * 0.36, color: SaberColors.textSecondary),
    );
  }
}

/// Warna status laporan di layar.
class SaberStatusBadge extends StatelessWidget {
  const SaberStatusBadge({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: SaberTypography.labelSm.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

/// Tampilan layar kosong, dipakai saat tidak ada data.
class SaberEmptyState extends StatelessWidget {
  const SaberEmptyState({
    super.key,
    required this.judul,
    required this.deskripsi,
    this.ikon = Icons.inbox_outlined,
    this.aksi,
  });

  final String judul;
  final String deskripsi;
  final IconData ikon;
  final Widget? aksi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(SaberSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: SaberColors.primaryTint,
                shape: BoxShape.circle,
              ),
              child: Icon(ikon, size: 32, color: SaberColors.primaryDark),
            ),
            const SizedBox(height: SaberSpacing.lg),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
            ),
            const SizedBox(height: SaberSpacing.sm),
            Text(
              deskripsi,
              textAlign: TextAlign.center,
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            ),
            if (aksi != null) ...[
              const SizedBox(height: SaberSpacing.xl),
              aksi!,
            ],
          ],
        ),
      ),
    );
  }
}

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

/// Latar header gelap memakai foto dedaunan tropis Saber.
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

/// Ilustrasi datar Saber dari aset SVG.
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
