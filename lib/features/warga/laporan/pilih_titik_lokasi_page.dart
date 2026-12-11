import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';

/// Layar pilihan titik lokasi di peta.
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
            subjudul: 'Geser peta untuk menentukan titik',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: widget.awal,
                    initialZoom: 16,
                    onTap: (TapPosition _, LatLng point) =>
                        setState(() => _titik = point),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.kelompok4.saber',
                    ),
                  ],
                ),
                // Lingkaran radius 50 meter dengan titik di tengah.
                IgnorePointer(
                  child: Center(
                    child: Container(
                      width: 112,
                      height: 112,
                      decoration: BoxDecoration(
                        color: SaberColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: SaberColors.primary.withValues(alpha: 0.5),
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.location_on,
                          size: 44,
                          color: SaberColors.primaryDark,
                        ),
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  top: SaberSpacing.lg,
                  left: SaberSpacing.pageMargin,
                  right: SaberSpacing.pageMargin,
                  child: _BarisCari(),
                ),
              ],
            ),
          ),
          _LembarAlamat(titik: _titik),
        ],
      ),
    );
  }
}

/// Baris pencarian di atas peta.
class _BarisCari extends StatelessWidget {
  const _BarisCari();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x141F2937), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: SaberColors.textVariant),
          const SizedBox(width: SaberSpacing.sm),
          Expanded(
            child: Text(
              'Cari alamat atau nama jalan',
              style: SaberTypography.bodyMd.copyWith(
                color: SaberColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lembar alamat di bawah peta.
class _LembarAlamat extends StatelessWidget {
  const _LembarAlamat({required this.titik});

  final LatLng titik;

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
            'Jl. Tukad Yeh Aya No. 42, Panjer',
            style: SaberTypography.titleLg.copyWith(
              color: SaberColors.textPrimary,
            ),
          ),
          const SizedBox(height: SaberSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${titik.latitude.toStringAsFixed(4)}, ${titik.longitude.toStringAsFixed(4)}',
                style: SaberTypography.monoMd.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
              Text(
                'Aman · Radius 50m',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          SaberPrimaryButton(
            label: 'Gunakan Titik Ini',
            onPressed: () => Navigator.of(context).pop(titik),
          ),
        ],
      ),
    );
  }
}
