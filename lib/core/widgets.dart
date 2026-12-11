import 'dart:math' as math;

import 'package:flutter/material.dart';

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

/// Logo Saber di pojok kiri atas: ikon daun + nama aplikasi.
class SaberBrandMark extends StatelessWidget {
  const SaberBrandMark({super.key, this.color = SaberColors.primaryDark, this.size = 24});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.eco, size: size, color: color),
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

/// Pemisah gelombang antara dua bagian layar.
///
/// `topColor` mengisi bagian atas, `bottomColor` bagian bawah, dan batasnya
/// berupa gelombang organik.
class SaberWaveDivider extends StatelessWidget {
  const SaberWaveDivider({
    super.key,
    required this.topColor,
    required this.bottomColor,
    this.amplitude = 28,
  });

  final Color topColor;
  final Color bottomColor;
  final double amplitude;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: amplitude * 2,
      child: CustomPaint(
        painter: _WavePainter(
          topColor: topColor,
          bottomColor: bottomColor,
          amplitude: amplitude,
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter({
    required this.topColor,
    required this.bottomColor,
    required this.amplitude,
  });

  final Color topColor;
  final Color bottomColor;
  final double amplitude;

  @override
  void paint(Canvas canvas, Size size) {
    final Path wave = Path()
      ..moveTo(0, amplitude)
      ..cubicTo(size.width * 0.3, 0, size.width * 0.7, amplitude * 2, size.width, amplitude);

    canvas.drawRect(Offset.zero & size, Paint()..color = topColor);

    final Path bawah = Path.from(wave)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bawah, Paint()..color = bottomColor);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.topColor != topColor ||
      oldDelegate.bottomColor != bottomColor ||
      oldDelegate.amplitude != amplitude;
}

/// Placeholder foto laporan.
///
/// PLACEHOLDER: desain Stitch memakai foto unggahan. Aset foto belum ada,
/// jadi kotak ini hanya menandai posisi foto sampai asetnya tersedia.
class SaberPhotoPlaceholder extends StatelessWidget {
  const SaberPhotoPlaceholder({super.key, this.size = 56, this.ikon});

  final double size;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.sm),
        border: Border.all(color: SaberColors.border),
      ),
      child: Icon(
        ikon ?? Icons.photo_camera_outlined,
        size: size * 0.36,
        color: SaberColors.textSecondary,
      ),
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
/// header terlihat melengkung seperti desain Stitch.
class SaberWaveEdge extends StatelessWidget {
  const SaberWaveEdge({
    super.key,
    required this.color,
    this.amplitude = 22,
  });

  final Color color;
  final double amplitude;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: amplitude * 1.6,
      child: CustomPaint(
        painter: _WaveEdgePainter(color: color, amplitude: amplitude),
      ),
    );
  }
}

class _WaveEdgePainter extends CustomPainter {
  const _WaveEdgePainter({required this.color, required this.amplitude});

  final Color color;
  final double amplitude;

  @override
  void paint(Canvas canvas, Size size) {
    final Path wave = Path()
      ..moveTo(0, amplitude)
      ..cubicTo(size.width * 0.3, 0, size.width * 0.7, amplitude * 2, size.width, amplitude);

    final Path bawah = Path.from(wave)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bawah, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WaveEdgePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.amplitude != amplitude;
}

/// Latar header gelap.
///
/// PLACEHOLDER: desain Stitch memakai foto dedaunan. Aset foto belum dibuat,
/// jadi header sekarang memakai gradasi hijau polos. Ganti dengan gambar
/// dedaunan asli saat asetnya tersedia.
class SaberHeaderBackground extends StatelessWidget {
  const SaberHeaderBackground({super.key, this.scrim = 0.2});

  /// Ketebalan lapisan gelap di atas dasar hijau.
  final double scrim;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A8A2F), Color(0xFF2F7A2A)],
        ),
      ),
      child: SizedBox.expand(
        child: ColoredBox(
          color: SaberColors.primaryDark.withValues(alpha: scrim),
        ),
      ),
    );
  }
}

/// Ilustrasi datar Saber. Aset dibuat sendiri, bukan disalin dari Stitch.
enum SaberIllustration { lapor, status, poin }

class SaberIllustrationView extends StatelessWidget {
  const SaberIllustrationView(this.variant, {super.key, this.width = 220});

  final SaberIllustration variant;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.8,
      child: CustomPaint(painter: _SaberIllustrationPainter(variant)),
    );
  }
}

class _SaberIllustrationPainter extends CustomPainter {
  _SaberIllustrationPainter(this.variant);

  final SaberIllustration variant;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint bg = Paint()..color = SaberColors.primaryTint;
    final Paint primary = Paint()..color = SaberColors.primary;
    final Paint accent = Paint()..color = SaberColors.accent;
    final Paint amber = Paint()..color = const Color(0xFFF59E0B);

    // Blob dasar: bidang hijau muda membulat.
    final RRect blob = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, size.height * 0.1, size.width, size.height * 0.8),
      const Radius.circular(80),
    );
    canvas.drawRRect(blob, bg);

    switch (variant) {
      case SaberIllustration.lapor:
        _lapor(canvas, size, primary, amber);
      case SaberIllustration.status:
        _status(canvas, size, primary, accent);
      case SaberIllustration.poin:
        _poin(canvas, size, primary, amber);
    }
  }

  /// Sapu dan tong sampah.
  void _lapor(Canvas canvas, Size size, Paint primary, Paint amber) {
    final double cx = size.width * 0.36;
    final double cy = size.height * 0.58;

    // Tong sampah.
    final Path tong = Path()
      ..moveTo(cx - 26, cy - 34)
      ..lineTo(cx + 26, cy - 34)
      ..lineTo(cx + 18, cy + 26)
      ..lineTo(cx - 18, cy + 26)
      ..close();
    canvas.drawPath(tong, primary);
    canvas.drawRect(Rect.fromLTWH(cx - 30, cy - 42, 60, 10), primary);
    canvas.drawRect(Rect.fromLTWH(cx - 6, cy - 54, 12, 12), primary);

    // Sapu condong.
    final Paint handle = Paint()
      ..color = SaberColors.primaryDark
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(size.width * 0.62, size.height * 0.18),
      Offset(size.width * 0.7, size.height * 0.62),
      handle,
    );
    final Path sapu = Path()
      ..moveTo(size.width * 0.62, size.height * 0.6)
      ..lineTo(size.width * 0.78, size.height * 0.56)
      ..lineTo(size.width * 0.74, size.height * 0.82)
      ..close();
    canvas.drawPath(sapu, amber);
  }

  /// Alur status: tiga titik bertaut.
  void _status(Canvas canvas, Size size, Paint primary, Paint accent) {
    final Paint line = Paint()
      ..color = SaberColors.border
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final double y = size.height * 0.5;
    canvas.drawLine(Offset(size.width * 0.24, y), Offset(size.width * 0.76, y), line);

    final List<Offset> titik = [
      Offset(size.width * 0.28, y),
      Offset(size.width * 0.5, y),
      Offset(size.width * 0.72, y),
    ];
    canvas.drawCircle(titik[0], 16, primary);
    canvas.drawCircle(titik[1], 16, accent);
    canvas.drawCircle(titik[2], 16, Paint()..color = SaberColors.border);

    final Paint label = Paint()..color = SaberColors.textPrimary;
    canvas.drawRect(
      Rect.fromLTWH(titik[0].dx - 12, y + 26, 24, 6),
      label,
    );
    canvas.drawRect(
      Rect.fromLTWH(titik[1].dx - 12, y + 26, 24, 6),
      label,
    );
  }

  /// Poin: bintang dan koin.
  void _poin(Canvas canvas, Size size, Paint primary, Paint amber) {
    final Offset center = Offset(size.width * 0.42, size.height * 0.5);
    final Path star = Path();
    for (int i = 0; i < 10; i++) {
      final double radius = i.isEven ? 42 : 19;
      final double angle = -math.pi / 2 + i * math.pi / 5;
      final Offset p = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    star.close();
    canvas.drawPath(star, primary);

    canvas.drawCircle(Offset(size.width * 0.72, size.height * 0.62), 22, amber);
  }

  @override
  bool shouldRepaint(_SaberIllustrationPainter oldDelegate) =>
      oldDelegate.variant != variant;
}
