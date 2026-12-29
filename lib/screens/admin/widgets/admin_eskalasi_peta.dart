import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/widgets.dart';
import 'admin_card.dart';
import 'admin_chip.dart';

/// Peta titik eskalasi di panel admin.
class EskalasiPeta extends StatelessWidget {
  const EskalasiPeta({super.key, required this.laporan});

  final List<Report> laporan;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SizedBox(
            height: 420,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(-8.6894, 115.2281),
                initialZoom: 12,
                maxZoom: saberMapMaxZoom,
                cameraConstraint: saberMapBoundsConstraint,
              ),
              children: [
                saberOsmTileLayer(),
                MarkerLayer(
                  markers: [
                    for (final Report r in laporan)
                      Marker(
                        point: LatLng(r.lat, r.lon),
                        width: 28,
                        height: 28,
                        child: Icon(
                          r.status == ReportStatus.diangkut
                              ? Icons.local_shipping
                              : Icons.warning_amber_rounded,
                          color: r.status == ReportStatus.diangkut
                              ? SaberColors.statusDiangkut
                              : SaberColors.statusTerlambat,
                          size: 26,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.md),
            child: Row(
              children: [
                const AdminChip(
                  label: 'Terlambat (>48j)',
                  warna: SaberColors.statusTerlambat,
                ),
                const SizedBox(width: 8),
                const AdminChip(
                  label: 'Sedang Diangkut',
                  warna: SaberColors.statusDiangkut,
                ),
                const Spacer(),
                Text(
                  'Denpasar Selatan · Live',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
