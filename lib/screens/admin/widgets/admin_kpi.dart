import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'admin_card.dart';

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

  /// True untuk kartu utama yang latar hijauunya.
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
