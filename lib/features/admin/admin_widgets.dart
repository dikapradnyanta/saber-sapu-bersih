import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Kartu putih dengan garis tipis, dipakai di seluruh panel admin.
class AdminCard extends StatelessWidget {
  const AdminCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.color = SaberColors.surface,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
      ),
      child: child,
    );
  }
}

/// Judul halaman, deskripsi singkat, dan tombol aksi di kanan.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({
    super.key,
    required this.judul,
    this.deskripsi,
    this.aksi = const <Widget>[],
  });

  final String judul;
  final String? deskripsi;
  final List<Widget> aksi;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: SaberTypography.headlineLg.copyWith(
                  color: SaberColors.textPrimary,
                ),
              ),
              if (deskripsi != null) ...[
                const SizedBox(height: 4),
                Text(
                  deskripsi!,
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (aksi.isNotEmpty) ...[
          const SizedBox(width: SaberSpacing.lg),
          Wrap(spacing: SaberSpacing.sm, children: aksi),
        ],
      ],
    );
  }
}

/// Kartu angka: label, nilai besar, dan keterangan kecil.
class AdminKpiCard extends StatelessWidget {
  const AdminKpiCard({
    super.key,
    required this.label,
    required this.nilai,
    this.keterangan,
    this.ikon,
    this.utama = false,
  });

  final String label;
  final String nilai;
  final String? keterangan;
  final IconData? ikon;

  /// True untuk kartu utama yang latar hijaunya.
  final bool utama;

  @override
  Widget build(BuildContext context) {
    final Color latar = utama ? SaberColors.primaryDark : SaberColors.surface;
    final Color teks = utama ? SaberColors.onPrimary : SaberColors.textPrimary;
    final Color teksMuted =
        utama ? SaberColors.onPrimary.withValues(alpha: 0.75) : SaberColors.textVariant;

    return AdminCard(
      color: latar,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: SaberTypography.labelSm.copyWith(color: teksMuted),
                ),
              ),
              if (ikon != null)
                Icon(ikon, size: 18, color: utama ? SaberColors.onPrimary : SaberColors.primary),
            ],
          ),
          const SizedBox(height: SaberSpacing.sm),
          Text(
            nilai,
            style: SaberTypography.displayLg.copyWith(
              color: teks,
              fontSize: 30,
            ),
          ),
          if (keterangan != null) ...[
            const SizedBox(height: 2),
            Text(
              keterangan!,
              style: SaberTypography.labelSm.copyWith(color: teksMuted),
            ),
          ],
        ],
      ),
    );
  }
}

/// Deretan kartu KPI: lebar kartu dibagi rata sesuai lebar layar.
class AdminKpiGrid extends StatelessWidget {
  const AdminKpiGrid({super.key, required this.kartu});

  /// Kartu yang ditampilkan.
  final List<Widget> kartu;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final int n = c.maxWidth > 900
            ? 4
            : (c.maxWidth > 560 ? 2 : 1);
        final double lebar = (c.maxWidth - SaberSpacing.lg * (n - 1)) / n;
        return Wrap(
          spacing: SaberSpacing.lg,
          runSpacing: SaberSpacing.lg,
          children: [
            for (final Widget k in kartu)
              SizedBox(width: lebar, child: k),
          ],
        );
      },
    );
  }
}

/// Label status berwarna, contoh "Aktif" atau "Terlambat".
class AdminChip extends StatelessWidget {
  const AdminChip({
    super.key,
    required this.label,
    required this.warna,
    this.ikon,
  });

  final String label;
  final Color warna;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(SaberRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[
            Icon(ikon, size: 14, color: warna),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SaberTypography.labelSm.copyWith(
                color: warna,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tombol kecil: outline hijau, dipakai untuk aksi tabel.
class AdminOutlineButton extends StatelessWidget {
  const AdminOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.ikon,
    this.warna = SaberColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? ikon;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: ikon == null ? const SizedBox.shrink() : Icon(ikon, size: 16),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: warna,
        side: BorderSide(color: warna.withValues(alpha: 0.4)),
        minimumSize: const Size(0, 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        textStyle: SaberTypography.labelSm.copyWith(fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SaberRadius.sm),
        ),
      ),
    );
  }
}

/// Tombol utama hijau, dipakai untuk aksi utama halaman.
class AdminPrimaryButton extends StatelessWidget {
  const AdminPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.ikon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onPressed,
      icon: ikon == null ? const SizedBox.shrink() : Icon(ikon, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: SaberColors.primary,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        textStyle: SaberTypography.labelLg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SaberRadius.sm),
        ),
      ),
    );
  }
}

/// Grafik batang mingguan sederhana.
class AdminBarChart extends StatelessWidget {
  const AdminBarChart({
    super.key,
    required this.nilai,
    required this.label,
    this.warna = SaberColors.primary,
  });

  /// Jumlah laporan per hari, 7 hari terakhir.
  final List<int> nilai;

  /// Label hari di bawah batang.
  final List<String> label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final int tertinggi = nilai.fold<int>(1, (int a, int b) => b > a ? b : a);
    return SizedBox(
      height: 156,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < nilai.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${nilai[i]}',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 12 + (96 * nilai[i] / tertinggi),
                    decoration: BoxDecoration(
                      color: warna,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label[i],
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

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

/// Baris tabel: judul, isi, dan lebar kolom.
class AdminTableRow extends StatelessWidget {
  const AdminTableRow({
    super.key,
    required this.sel,
    required this.judul,
    this.kolom = const <Widget>[],
    this.onTap,
  });

  final bool sel;
  final Widget judul;
  final List<Widget> kolom;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: sel ? SaberColors.primaryTint.withValues(alpha: 0.55) : null,
          border: const Border(
            bottom: BorderSide(color: SaberColors.border),
          ),
        ),
        child: Row(
          children: [
            Expanded(flex: 5, child: judul),
            for (final Widget k in kolom) ...[
              const SizedBox(width: SaberSpacing.md),
              Expanded(child: k),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kepala kolom tabel.
class AdminTableHead extends StatelessWidget {
  const AdminTableHead({super.key, required this.judul});

  final List<String> judul;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: SaberColors.border)),
      ),
      child: Row(
        children: [
          for (int i = 0; i < judul.length; i++)
            Expanded(
              flex: i == 0 ? 5 : 3,
              child: Text(
                judul[i],
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Avatar lingkaran berisi inisial.
class AdminAvatar extends StatelessWidget {
  const AdminAvatar({super.key, required this.nama, this.radius = 18});

  final String nama;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final List<String> bagian = nama.trim().split(RegExp(r'\s+'));
    final String inisial = bagian.length > 1
        ? '${bagian.first[0]}${bagian[1][0]}'.toUpperCase()
        : nama.trim().isEmpty
            ? '?'
            : nama.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      backgroundColor: SaberColors.primaryTint,
      child: Text(
        inisial,
        style: SaberTypography.labelSm.copyWith(
          color: SaberColors.primaryDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
