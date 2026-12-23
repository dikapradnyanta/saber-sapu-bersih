import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Kartu titik lokasi GPS.
class KartuLokasi extends StatelessWidget {
  const KartuLokasi({
    super.key,
    required this.titik,
    required this.alamat,
    required this.duplicate,
  });

  final LatLng titik;
  final String? alamat;
  final bool duplicate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Row(
        children: [
          const SaberPhotoPlaceholder(
            size: 48,
            assetPath: 'assets/img/saber_svc_map.svg',
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  alamat ?? 'Pilih titik di peta',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.textPrimary,
                  ),
                ),
                Text(
                  '${titik.latitude.toStringAsFixed(4)}, ${titik.longitude.toStringAsFixed(4)}',
                  style: SaberTypography.bodyMd.copyWith(color: SaberColors.primaryDark),
                ),
                Text(
                  duplicate
                      ? 'Ada laporan serupa dalam radius 50m'
                      : 'Titik aman · Belum ada laporan serupa radius 50m',
                  style: SaberTypography.labelSm.copyWith(
                    color: duplicate ? SaberColors.statusTerlambat : SaberColors.secondary,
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
