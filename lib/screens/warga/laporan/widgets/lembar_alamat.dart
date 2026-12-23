import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Lembar alamat di bawah peta.
class LembarAlamat extends StatelessWidget {
  const LembarAlamat({
    super.key,
    required this.titik,
    required this.alamat,
    required this.memuat,
    required this.duplikat,
    required this.onSimpan,
  });

  final LatLng titik;
  final String? alamat;
  final bool memuat;
  final bool duplikat;
  final VoidCallback onSimpan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.md,
        SaberSpacing.pageMargin,
        SaberSpacing.xxl,
      ),
      decoration: const BoxDecoration(
        color: SaberColors.surface,
        border: Border(top: BorderSide(color: SaberColors.border)),
        boxShadow: [
          BoxShadow(color: Color(0x141F2937), blurRadius: 24, offset: Offset(0, -8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: SaberColors.border,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            'Alamat Terpilih',
            style: SaberTypography.labelSm.copyWith(
              color: SaberColors.textVariant,
            ),
          ),
          const SizedBox(height: SaberSpacing.xs),
          Text(
            memuat ? 'Memuat alamat…' : (alamat ?? 'Alamat tidak ditemukan'),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: SaberTypography.titleLg.copyWith(
              color: SaberColors.textPrimary,
            ),
          ),
          const SizedBox(height: SaberSpacing.sm),
          Text(
            '${titik.latitude.toStringAsFixed(4)}, ${titik.longitude.toStringAsFixed(4)}',
            style: SaberTypography.monoMd.copyWith(
              color: SaberColors.textVariant,
            ),
          ),
          const SizedBox(height: SaberSpacing.xs),
          Text(
            duplikat
                ? 'Ada laporan serupa dalam radius 50m'
                : 'Titik aman · Belum ada laporan serupa radius 50m',
            style: SaberTypography.labelSm.copyWith(
              color: duplikat
                  ? SaberColors.statusTerlambat
                  : SaberColors.secondary,
            ),
          ),
          const SizedBox(height: SaberSpacing.lg),
          SaberPrimaryButton(
            label: 'Gunakan Titik Ini',
            onPressed: onSimpan,
          ),
        ],
      ),
    );
  }
}
