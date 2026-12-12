import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/formatters.dart';
import '../../core/status_style.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../../data/repository_scope.dart';
import '../../domain/overdue.dart';
import '../../domain/report_status.dart';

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
  });

  /// Callback saat marker laporan ditekan (dihubungkan ke detail laporan T20).
  final ValueChanged<Report>? onTapLaporan;

  /// Opsional untuk pengujian tanda Terlambat yang deterministik.
  final DateTime Function()? sekarang;

  /// Dinaikkan saat status laporan berubah, supaya peta dimuat ulang.
  final int refreshToken;

  @override
  State<PetaLaporanPetugasPage> createState() => _PetaLaporanPetugasPageState();
}

class _PetaLaporanPetugasPageState extends State<PetaLaporanPetugasPage> {
  SaberRepository? _repo;
  bool _sedangMemuat = true;
  String? _pesanError;
  List<Report> _laporanValid = const <Report>[];
  int _token = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SaberRepository repo = SaberScope.of(context);
    if (_repo != repo || _token != widget.refreshToken) {
      _repo = repo;
      _token = widget.refreshToken;
      _muatLaporan();
    }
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

    setState(() {
      _sedangMemuat = true;
      _pesanError = null;
    });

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
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: SaberColors.primary),
            SizedBox(height: SaberSpacing.md),
            Text('Memuat peta laporan...'),
          ],
        ),
      );
    }

    if (_pesanError != null) {
      return SaberEmptyState(
        judul: 'Peta tidak dapat dimuat',
        deskripsi: _pesanError!,
        ikon: Icons.error_outline,
        aksi: SizedBox(
          width: 200,
          child: SaberPrimaryButton(
            label: 'Coba Lagi',
            onPressed: _muatLaporan,
          ),
        ),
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
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.kelompok4.saber',
            ),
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
                  child: _MarkerLaporan(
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
          child: _LegendaPeta(),
        ),
      ],
    );
  }
}

class _MarkerLaporan extends StatelessWidget {
  const _MarkerLaporan({
    required this.laporan,
    required this.terlambat,
    required this.onTap,
  });

  final Report laporan;
  final bool terlambat;
  final VoidCallback onTap;

  IconData get _ikonStatus => switch (laporan.status) {
        ReportStatus.dilaporkan => Icons.report_problem_outlined,
        ReportStatus.diverifikasi => Icons.verified_outlined,
        ReportStatus.diangkut => Icons.local_shipping_outlined,
        ReportStatus.selesai => Icons.check_circle_outline,
        ReportStatus.ditolak => Icons.cancel_outlined,
      };

  @override
  Widget build(BuildContext context) {
    final Color warna =
        terlambat ? SaberColors.statusTerlambat : statusColor(laporan.status);

    return GestureDetector(
      onTap: onTap,
      child: Tooltip(
        message:
            '${nomorTiket(laporan.id)} · ${statusLabel(laporan.status)}${terlambat ? ' (Terlambat)' : ''}',
        child: Container(
          decoration: BoxDecoration(
            color: warna,
            shape: BoxShape.circle,
            border: Border.all(color: SaberColors.surface, width: 2.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Icon(
            terlambat ? Icons.warning_amber_rounded : _ikonStatus,
            color: SaberColors.onPrimary,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _LegendaPeta extends StatelessWidget {
  const _LegendaPeta();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SaberSpacing.md,
        vertical: SaberSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: SaberColors.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _ItemLegenda(
              label: 'Dilaporkan',
              warna: SaberColors.statusDilaporkan,
            ),
            _ItemLegenda(
              label: 'Diverifikasi',
              warna: SaberColors.statusDiverifikasi,
            ),
            _ItemLegenda(
              label: 'Diangkut',
              warna: SaberColors.statusDiangkut,
            ),
            _ItemLegenda(
              label: 'Selesai',
              warna: SaberColors.statusSelesai,
            ),
            _ItemLegenda(
              label: 'Terlambat',
              warna: SaberColors.statusTerlambat,
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemLegenda extends StatelessWidget {
  const _ItemLegenda({required this.label, required this.warna});

  final String label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: SaberSpacing.md),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: warna, shape: BoxShape.circle),
          ),
          const SizedBox(width: SaberSpacing.xs),
          Text(
            label,
            style: SaberTypography.labelSm.copyWith(
              color: SaberColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
