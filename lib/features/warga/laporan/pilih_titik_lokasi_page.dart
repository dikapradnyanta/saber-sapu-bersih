import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';

/// Layar выбор titik lokasi di peta.
class PilihTitikLokasiPage extends StatefulWidget {
  const PilihTitikLokasiPage({super.key, required this.awal});

  /// Titik yang dipilih sebelumnya.
  final LatLng awal;

  @override
  State<PilihTitikLokasiPage> createState() => _PilihTitikLokasiPageState();
}

class _PilihTitikLokasiPageState extends State<PilihTitikLokasiPage> {
  late LatLng _titik = widget.awal;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Pilih Titik Lokasi',
            subjudul: '${_titik.latitude.toStringAsFixed(4)}, '
                '${_titik.longitude.toStringAsFixed(4)}',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: widget.awal,
                initialZoom: 16,
                onTap: (TapPosition _, LatLng point) => setState(() => _titik = point),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.kelompok4.saber',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _titik,
                      width: 44,
                      height: 44,
                      child: const Icon(
                        Icons.location_on,
                        size: 44,
                        color: SaberColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.pageMargin),
            child: SaberPrimaryButton(
              label: 'Simpan Titik',
              onPressed: () => Navigator.of(context).pop(_titik),
            ),
          ),
        ],
      ),
    );
  }
}
