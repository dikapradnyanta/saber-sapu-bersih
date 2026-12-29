import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/overdue.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/widgets.dart';
import 'widgets/daftar_thumbnail_laporan.dart';
import 'widgets/petugas_notif_button.dart';
import 'widgets/peta_marker_laporan.dart';

/// Koordinat awal kamera peta (Denpasar).
const LatLng _pusatDenpasar = LatLng(-8.6705, 115.2126);

enum _FilterPeta { semua, baru, terlambat }

/// Layar Peta Tugas Petugas sesuai desain Stitch `Peta Tugas Petugas`.
///
/// Menampilkan titik laporan pada OpenStreetMap dengan filter chip (`Semua`,
/// `Baru`, `Terlambat`), tombol pusatkan lokasi, dan kartu tugas terpilih di
/// bagian bawah peta.
class PetaLaporanPetugasPage extends StatefulWidget {
  const PetaLaporanPetugasPage({
    super.key,
    this.onTapLaporan,
    this.sekarang,
    this.refreshToken = 0,
    this.leading,
  });

  final ValueChanged<Report>? onTapLaporan;
  final DateTime Function()? sekarang;
  final int refreshToken;
  final Widget? leading;

  @override
  State<PetaLaporanPetugasPage> createState() => _PetaLaporanPetugasPageState();
}

class _PetaLaporanPetugasPageState extends State<PetaLaporanPetugasPage> {
  final MapController _mapController = MapController();
  SaberRepository? _repo;
  bool _sedangMemuat = true;
  String? _pesanError;
  List<Report> _laporanValid = const <Report>[];
  Report? _terpilih;
  _FilterPeta _filter = _FilterPeta.semua;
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
      _langganan = repo.watchLaporan().listen((_) => _muatLaporan());
    }
  }

  @override
  void dispose() {
    _langganan?.cancel();
    _mapController.dispose();
    super.dispose();
  }

  bool _lokasiValid(Report r) {
    if (!r.lat.isFinite || !r.lon.isFinite) return false;
    if (r.lat < -90 || r.lat > 90 || r.lon < -180 || r.lon > 180) return false;
    if (r.lat == 0 && r.lon == 0) return false;
    return true;
  }

  Future<void> _muatLaporan() async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;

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
        _terpilih = valid.isEmpty
            ? null
            : (_terpilih != null && valid.any((Report r) => r.id == _terpilih!.id)
                ? valid.firstWhere((Report r) => r.id == _terpilih!.id)
                : valid.first);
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
    setState(() => _terpilih = laporan);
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
            judul: 'Peta Tugas',
            subjudul: subjudul,
            leading: widget.leading,
            trailing: const PetugasNotifButton(),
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
    final List<Report> baru = _laporanValid
        .where((Report r) => r.status == ReportStatus.dilaporkan)
        .toList();
    final List<Report> terlambatList = _laporanValid
        .where(
          (Report r) =>
              isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status),
        )
        .toList();

    final List<Report> tampil = switch (_filter) {
      _FilterPeta.semua => _laporanValid,
      _FilterPeta.baru => baru,
      _FilterPeta.terlambat => terlambatList,
    };

    final Report? aktif = tampil.isEmpty
        ? null
        : (tampil.any((Report r) => r.id == _terpilih?.id)
            ? tampil.firstWhere((Report r) => r.id == _terpilih!.id)
            : tampil.first);

    final LatLng pusatAwal = LatLng(
      _laporanValid.first.lat,
      _laporanValid.first.lon,
    );

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _laporanValid.isEmpty ? _pusatDenpasar : pusatAwal,
            initialZoom: 13,
            maxZoom: saberMapMaxZoom,
            cameraConstraint: saberMapBoundsConstraint,
          ),
          children: [
            saberOsmTileLayer(),
            MarkerLayer(
              markers: tampil.map((Report laporan) {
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
        Positioned(
          top: SaberSpacing.lg,
          left: SaberSpacing.pageMargin,
          right: SaberSpacing.pageMargin,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _ChipFilterPeta(
                  label: 'Semua (${_laporanValid.length})',
                  aktif: _filter == _FilterPeta.semua,
                  onTap: () => setState(() => _filter = _FilterPeta.semua),
                ),
                const SizedBox(width: SaberSpacing.sm),
                _ChipFilterPeta(
                  label: 'Baru (${baru.length})',
                  aktif: _filter == _FilterPeta.baru,
                  onTap: () => setState(() => _filter = _FilterPeta.baru),
                ),
                const SizedBox(width: SaberSpacing.sm),
                _ChipFilterPeta(
                  label: 'Terlambat (${terlambatList.length})',
                  aktif: _filter == _FilterPeta.terlambat,
                  peringatan: true,
                  onTap: () => setState(() => _filter = _FilterPeta.terlambat),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          bottom: SaberSpacing.lg,
          left: SaberSpacing.pageMargin,
          right: SaberSpacing.pageMargin,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: SaberColors.surface,
                shape: const CircleBorder(
                  side: BorderSide(color: SaberColors.border),
                ),
                elevation: 3,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _mapController.move(pusatAwal, 14),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.my_location,
                      size: 20,
                      color: SaberColors.primaryDark,
                    ),
                  ),
                ),
              ),
              if (aktif != null) ...[
                const SizedBox(height: SaberSpacing.sm),
                _KartuTugasPeta(
                  laporan: aktif,
                  terlambat: isOverdue(
                    dibuatPada: aktif.dibuatPada,
                    now: now,
                    status: aktif.status,
                  ),
                  onProses: () => widget.onTapLaporan?.call(aktif),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ChipFilterPeta extends StatelessWidget {
  const _ChipFilterPeta({
    required this.label,
    required this.aktif,
    required this.onTap,
    this.peringatan = false,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;
  final bool peringatan;

  @override
  Widget build(BuildContext context) {
    final Color bg = aktif
        ? (peringatan ? SaberColors.statusTerlambat : SaberColors.primary)
        : SaberColors.surface;
    final Color fg = aktif
        ? SaberColors.onPrimary
        : (peringatan ? SaberColors.statusTerlambat : SaberColors.textPrimary);
    final Color border = aktif
        ? bg
        : (peringatan
              ? SaberColors.statusTerlambat.withValues(alpha: 0.35)
              : SaberColors.border);

    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: border)),
      elevation: 1,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SaberSpacing.md,
            vertical: SaberSpacing.xs + 2,
          ),
          child: Text(
            label,
            style: SaberTypography.labelSm.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _KartuTugasPeta extends StatelessWidget {
  const _KartuTugasPeta({
    required this.laporan,
    required this.terlambat,
    required this.onProses,
  });

  final Report laporan;
  final bool terlambat;
  final VoidCallback onProses;

  @override
  Widget build(BuildContext context) {
    final String judul = laporan.alamat?.trim().isNotEmpty == true
        ? laporan.alamat!
        : (laporan.keterangan.isEmpty
              ? 'Laporan ${nomorTiket(laporan.id)}'
              : laporan.keterangan);
    final String statusTeks = terlambat
        ? 'Terlambat · Lewat 48 jam'
        : statusHint(laporan.status);

    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: SaberColors.textPrimary.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          ThumbnailLaporan(fotoUrl: laporan.fotoUrl),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: SaberSpacing.xs),
                    Text(
                      nomorTiket(laporan.id),
                      style: SaberTypography.monoMd.copyWith(
                        color: SaberColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  statusTeks,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SaberTypography.labelSm.copyWith(
                    color: terlambat
                        ? SaberColors.statusTerlambat
                        : SaberColors.secondary,
                  ),
                ),
                if (laporan.aiLabel != null &&
                    laporan.aiLabel!.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    laporan.aiSkor != null
                        ? '${laporan.aiLabel} (${(laporan.aiSkor! * 100).round()}%)'
                        : laporan.aiLabel!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.primaryDark,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: SaberSpacing.sm),
          FilledButton(
            onPressed: onProses,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.md),
              textStyle: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Proses'),
          ),
        ],
      ),
    );
  }
}
