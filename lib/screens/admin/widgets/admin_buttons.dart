import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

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
