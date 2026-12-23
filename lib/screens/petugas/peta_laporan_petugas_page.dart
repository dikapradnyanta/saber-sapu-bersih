import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/overdue.dart';
import 'widgets/peta_legenda.dart';
import 'widgets/peta_marker_laporan.dart';

/// Koordinat awal kamera peta (Denpasar).
const LatLng _pusatDenpasar = LatLng(-8.6705, 115.2126);

/// Layar peta titik laporan untuk panel petugas (T23).
///
/// Menampilkan seluruh laporan berlokasi valid sebagai marker pada OpenStreetMap
/// via `flutter_map` tanpa API key.
class PetaLaporanPetugasPage extends StatefulWidget {
  const PetaLaporanPetugasPage({
    super.key,
    this.onTapLaporan,
    this.sekarang,
    this.refreshToken = 0,
    this.leading,
  });

  /// Callback saat marker laporan ditekan (dihubungkan ke detail laporan T20).
  final ValueChanged<Report>? onTapLaporan;

  /// Opsional untuk pengujian tanda Terlambat yang deterministik.
  final DateTime Function()? sekarang;

  /// Dinaikkan saat status laporan berubah, supaya peta dimuat ulang.
  final int refreshToken;

  /// Tombol di kiri kepala halaman, dipakai saat halaman dibuka dari tab lain.
  final Widget? leading;

  @override
  State<PetaLaporanPetugasPage> createState() => _PetaLaporanPetugasPageState();
}

class _PetaLaporanPetugasPageState extends State<PetaLaporanPetugasPage> {
  SaberRepository? _repo;
  bool _sedangMemuat = true;
  String? _pesanError;
  List<Report> _laporanValid = const <Report>[];
  int _token = -1;
  StreamSubscription<void>? _langganan;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SaberRepository repo = SaberScope.of(context);
    if (_repo != repo || _token != widget.refreshToken) {
      _repo = repo;
      _token = widget.refreshToken;
      _muatLaporan();
      _langganan?.cancel();
      // Realtime: laporan atau status baru langsung memperbarui marker.
      _langganan = repo.watchLaporan().listen((_) => _muatLaporan());
    }
  }

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  bool _lokasiValid(Report r) {
    if (!r.lat.isFinite || !r.lon.isFinite) return false;
    if (r.lat < -90 || r.lat > 90 || r.lon < -180 || r.lon > 180) return false;
    // Lewati koordinat (0, 0) yang menandakan lokasi kosong.
    if (r.lat == 0 && r.lon == 0) return false;
    return true;
  }

  Future<void> _muatLaporan() async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;

    // Hanya layar kosong yang menampilkan pemuat; pembaruan realtime tidak
    // boleh membuat peta berkedip.
    if (_laporanValid.isEmpty) {
      setState(() {
        _sedangMemuat = true;
        _pesanError = null;
      });
    }

    try {
      final List<Report> semua = await repo.daftarLaporan();
      final List<Report> valid = semua.where(_lokasiValid).toList();
      if (!mounted) return;
      setState(() {
        _laporanValid = valid;
        _sedangMemuat = false;
      });
    } on Exception {
      if (!mounted) return;
      setState(() {
        _pesanError =
            'Gagal memuat titik laporan di peta. Periksa koneksi lalu coba lagi.';
        _sedangMemuat = false;
      });
    }
  }

  void _saatMarkerDitekan(Report laporan) {
    if (widget.onTapLaporan != null) {
      widget.onTapLaporan!(laporan);
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SaberColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(SaberRadius.lg)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(SaberSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SaberStatusBadge(
                    label: statusLabel(laporan.status),
                    color: statusColor(laporan.status),
                  ),
                  const Spacer(),
                  Text(
                    nomorTiket(laporan.id),
                    style: SaberTypography.monoMd.copyWith(
                      color: SaberColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: SaberSpacing.md),
              Text(
                laporan.alamat ??
                    (laporan.keterangan.isEmpty
                        ? 'Laporan sampah liar'
                        : laporan.keterangan),
                style: SaberTypography.titleMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: SaberSpacing.xs),
              Text(
                '${laporan.lat.toStringAsFixed(5)}, ${laporan.lon.toStringAsFixed(5)} · '
                '${formatTanggalJam(laporan.dibuatPada)}',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String subjudul = _sedangMemuat
        ? 'Memuat titik laporan...'
        : '${_laporanValid.length} titik di peta';

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Peta Laporan',
            subjudul: subjudul,
            leading: widget.leading,
            trailing: SaberHeaderIconButton(
              ikon: Icons.refresh,
              onPressed: _sedangMemuat ? () {} : _muatLaporan,
            ),
          ),
          Expanded(child: _bangunIsi()),
        ],
      ),
    );
  }

  Widget _bangunIsi() {
    if (_sedangMemuat) {
      return const SaberLoading(pesan: 'Memuat peta laporan...');
    }

    if (_pesanError != null) {
      return SaberErrorState(
        judul: 'Peta tidak dapat dimuat',
        pesan: _pesanError!,
        onCobaLagi: _muatLaporan,
      );
    }

    if (_laporanValid.isEmpty) {
      return SaberEmptyState(
        judul: 'Belum ada titik laporan',
        deskripsi: 'Laporan dengan lokasi koordinat valid akan tampil di peta.',
        ikon: Icons.map_outlined,
        aksi: SizedBox(
          width: 180,
          child: OutlinedButton(
            onPressed: _muatLaporan,
            child: const Text('Muat Ulang'),
          ),
        ),
      );
    }

    final DateTime now = (widget.sekarang ?? DateTime.now)();
    final LatLng pusatAwal = LatLng(
      _laporanValid.first.lat,
      _laporanValid.first.lon,
    );

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: _laporanValid.isEmpty ? _pusatDenpasar : pusatAwal,
            initialZoom: 13,
          ),
          children: [
            saberOsmTileLayer(),
            MarkerLayer(
              markers: _laporanValid.map((Report laporan) {
                final bool terlambat = isOverdue(
                  dibuatPada: laporan.dibuatPada,
                  now: now,
                  status: laporan.status,
                );
                return Marker(
                  point: LatLng(laporan.lat, laporan.lon),
                  width: 44,
                  height: 44,
                  child: MarkerLaporan(
                    laporan: laporan,
                    terlambat: terlambat,
                    onTap: () => _saatMarkerDitekan(laporan),
                  ),
                );
              }).toList(),
            ),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution(
                  'OpenStreetMap contributors',
                ),
              ],
            ),
          ],
        ),
        const Positioned(
          top: SaberSpacing.md,
          left: SaberSpacing.md,
          right: SaberSpacing.md,
          child: LegendaPeta(),
        ),
      ],
    );
  }
}
