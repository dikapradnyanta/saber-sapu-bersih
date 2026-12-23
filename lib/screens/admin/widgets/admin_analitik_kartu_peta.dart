import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/widgets.dart';
import 'admin_card.dart';

/// Kartu peta sebaran titik panas di analitik wilayah.
class AnalitikKartuPeta extends StatelessWidget {
  const AnalitikKartuPeta({super.key, required this.laporan});

  final List<Report> laporan;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Peta Sebaran Titik Panas',
                    style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                  ),
                ),
                Text(
                  'Kota Denpasar',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 260,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(-8.6894, 115.2281),
                initialZoom: 12,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                saberOsmTileLayer(),
                MarkerLayer(
                  markers: [
                    for (final Report r in laporan)
                      Marker(
                        point: LatLng(r.lat, r.lon),
                        width: 24,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: statusColor(r.status),
                            shape: BoxShape.circle,
                            border: Border.all(color: SaberColors.surface, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
