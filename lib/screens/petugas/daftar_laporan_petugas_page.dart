import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/overdue.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/services/cache_alamat.dart';
import 'package:saber/services/lokasi.dart';
import 'package:saber/state/saber_state.dart';
import 'package:saber/widgets.dart';
import 'widgets/daftar_thumbnail_laporan.dart';
import 'widgets/petugas_kpi_strip.dart';
import 'widgets/petugas_notif_button.dart';
import 'widgets/peta_marker_laporan.dart';

const LatLng _pusatDefault = LatLng(-8.6705, 115.2126);

/// Beranda Petugas sesuai desain Stitch `Beranda Petugas (Peta Tugas)`.
///
/// Menampilkan ringkasan KPI 3 kolom (`Baru Masuk`, `Perlu Angkut`, `Terlambat`),
/// pratinjau peta titik tugas, dan antrean prioritas laporan aktif.
class DaftarLaporanPetugasPage extends StatefulWidget {
  const DaftarLaporanPetugasPage({
    super.key,
    this.onTapLaporan,
    this.onBukaPeta,
    this.refreshToken = 0,
    this.sorotLaporanId,
  });

  final ValueChanged<Report>? onTapLaporan;
  final VoidCallback? onBukaPeta;
  final int refreshToken;
  final String? sorotLaporanId;

  @override
  State<DaftarLaporanPetugasPage> createState() =>
      _DaftarLaporanPetugasPageState();
}

class _DaftarLaporanPetugasPageState extends State<DaftarLaporanPetugasPage> {
  int _token = -1;
  String _wilayah = 'Denpasar Selatan';

  @override
  void initState() {
    super.initState();
    _muatWilayah();
  }

  Future<void> _muatWilayah() async {
    final AlamatRingkas? tersimpan = await CacheAlamat.baca();
    if (tersimpan == null || !mounted) return;
    if (tersimpan.kecamatan.trim().isNotEmpty) {
      setState(() => _wilayah = tersimpan.kecamatan);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_token != widget.refreshToken) {
      _token = widget.refreshToken;
      context.read<SaberState>().muatLaporan();
    }
  }

  Future<void> _muatLaporan() async {
    await context.read<SaberState>().muatLaporan();
  }

  bool _lokasiValid(Report r) =>
      r.lat.isFinite &&
      r.lon.isFinite &&
      r.lat >= -90 &&
      r.lat <= 90 &&
      r.lon >= -180 &&
      r.lon <= 180 &&
      !(r.lat == 0 && r.lon == 0);

  @override
  Widget build(BuildContext context) {
    final SaberState state = context.watch<SaberState>();
    final String subjudul = state.sedangMemuat
        ? 'Memuat laporan...'
        : 'Petugas · $_wilayah';

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Tugas Lapangan',
            subjudul: subjudul,
            trailing: const PetugasNotifButton(),
          ),
          Expanded(child: _bangunIsi(state)),
        ],
      ),
    );
  }

  Widget _bangunIsi(SaberState state) {
    if (state.sedangMemuat) {
      return const SaberLoading(pesan: 'Memuat daftar laporan...');
    }

    if (state.pesanError != null) {
      return SaberErrorState(
        judul: 'Tidak dapat memuat laporan',
        pesan: state.pesanError!,
        onCobaLagi: _muatLaporan,
      );
    }

    if (state.laporan.isEmpty) {
      return RefreshIndicator(
        color: SaberColors.primary,
        onRefresh: _muatLaporan,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 64),
            SaberEmptyState(
              judul: 'Belum ada laporan masuk',
              deskripsi:
                  'Semua laporan sampah liar dari warga akan muncul di sini.',
              aksi: SizedBox(
                width: 180,
                child: OutlinedButton(
                  onPressed: _muatLaporan,
                  child: const Text('Muat Ulang'),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final DateTime now = DateTime.now();
    final List<Report> semua = state.laporan;
    final int baruMasuk = semua
        .where((Report r) => r.status == ReportStatus.dilaporkan)
        .length;
    final int perluAngkut = semua
        .where(
          (Report r) =>
              r.status == ReportStatus.diverifikasi ||
              r.status == ReportStatus.diangkut,
        )
        .length;
    final int terlambatCount = semua
        .where(
          (Report r) =>
              isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status),
        )
        .length;

    final List<Report> antrean = semua
        .where((Report r) => !isTerminalStatus(r.status))
        .toList();
    final List<Report> daftarTampil = antrean.isNotEmpty ? antrean : semua;
    final List<Report> titikPeta =
        daftarTampil.where(_lokasiValid).toList();

    return RefreshIndicator(
      color: SaberColors.primary,
      onRefresh: _muatLaporan,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          SaberSpacing.pageMargin,
          SaberSpacing.xl,
          SaberSpacing.pageMargin,
          SaberSpacing.xl,
        ),
        children: [
          PetugasKpiStrip(
            items: [
              PetugasKpiItem(
                nilai: '$baruMasuk',
                label: 'Baru Masuk',
                latar: SaberColors.primaryDark,
                warnaTeks: SaberColors.onPrimary,
              ),
              PetugasKpiItem(
                nilai: '$perluAngkut',
                label: 'Perlu Angkut',
                latar: SaberColors.secondary,
                warnaTeks: SaberColors.onPrimary,
              ),
              PetugasKpiItem(
                nilai: '$terlambatCount',
                label: 'Terlambat',
                latar: SaberColors.statusTerlambat,
                warnaTeks: SaberColors.onPrimary,
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Peta Titik Tugas',
                style: SaberTypography.titleMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (widget.onBukaPeta != null)
                TextButton(
                  onPressed: widget.onBukaPeta,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Buka peta penuh',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.primaryDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SaberSpacing.sm),
          _PratinjauPetaTugas(
            titik: titikPeta,
            now: now,
            onTapPeta: widget.onBukaPeta,
            onTapLaporan: widget.onTapLaporan,
          ),
          const SizedBox(height: SaberSpacing.xl),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Antrean Prioritas',
                style: SaberTypography.titleMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Terdekat dulu',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.sm),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daftarTampil.length,
            separatorBuilder: (_, __) => const Divider(
              height: 1,
              color: SaberColors.border,
            ),
            itemBuilder: (BuildContext context, int index) {
              final Report item = daftarTampil[index];
              final bool terlambat = isOverdue(
                dibuatPada: item.dibuatPada,
                now: now,
                status: item.status,
              );
              return _BarisAntreanTugas(
                laporan: item,
                terlambat: terlambat,
                utama: index == 0,
                disorot: item.id == widget.sorotLaporanId,
                onTap: widget.onTapLaporan == null
                    ? null
                    : () => widget.onTapLaporan!(item),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PratinjauPetaTugas extends StatelessWidget {
  const _PratinjauPetaTugas({
    required this.titik,
    required this.now,
    this.onTapPeta,
    this.onTapLaporan,
  });

  final List<Report> titik;
  final DateTime now;
  final VoidCallback? onTapPeta;
  final ValueChanged<Report>? onTapLaporan;

  @override
  Widget build(BuildContext context) {
    final LatLng pusat = titik.isEmpty
        ? _pusatDefault
        : LatLng(titik.first.lat, titik.first.lon);

    return ClipRRect(
      borderRadius: BorderRadius.circular(SaberRadius.lg),
      child: Container(
        height: 176,
        decoration: BoxDecoration(
          color: SaberColors.primaryTint,
          borderRadius: BorderRadius.circular(SaberRadius.lg),
          border: Border.all(color: SaberColors.border.withValues(alpha: 0.7)),
        ),
        child: Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: pusat,
                initialZoom: 13,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.none,
                ),
                onTap: (_, __) => onTapPeta?.call(),
              ),
              children: [
                saberOsmTileLayer(),
                MarkerLayer(
                  markers: titik.take(8).map((Report r) {
                    final bool terlambat = isOverdue(
                      dibuatPada: r.dibuatPada,
                      now: now,
                      status: r.status,
                    );
                    return Marker(
                      point: LatLng(r.lat, r.lon),
                      width: 36,
                      height: 36,
                      child: MarkerLaporan(
                        laporan: r,
                        terlambat: terlambat,
                        onTap: () => onTapLaporan?.call(r),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            if (titik.isEmpty)
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SaberSpacing.md,
                    vertical: SaberSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: SaberColors.surface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Belum ada titik aktif',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BarisAntreanTugas extends StatelessWidget {
  const _BarisAntreanTugas({
    required this.laporan,
    required this.terlambat,
    required this.utama,
    this.disorot = false,
    this.onTap,
  });

  final Report laporan;
  final bool terlambat;
  final bool utama;
  final bool disorot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String judul = laporan.alamat?.trim().isNotEmpty == true
        ? laporan.alamat!
        : (laporan.keterangan.isEmpty
              ? 'Laporan ${nomorTiket(laporan.id)}'
              : laporan.keterangan);
    final String infoWaktu = terlambat
        ? 'Lewat 48 jam'
        : 'Masuk ${formatWaktuRelatif(laporan.dibuatPada)}';
    final String statusTeks = terlambat
        ? 'Terlambat · Segera angkut'
        : statusHint(laporan.status);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      decoration: BoxDecoration(
        color: disorot ? SaberColors.primaryTint : Colors.transparent,
        borderRadius: BorderRadius.circular(SaberRadius.sm),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: SaberSpacing.md,
            horizontal: SaberSpacing.xs,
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
                            color: SaberColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: SaberSpacing.sm),
                      Text(
                        nomorTiket(laporan.id),
                        style: SaberTypography.monoMd.copyWith(
                          color: SaberColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    infoWaktu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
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
                      fontWeight:
                          terlambat ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SaberSpacing.sm),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: utama
                    ? SaberColors.primary
                    : SaberColors.surfaceContainer,
                shape: BoxShape.circle,
                border: utama
                    ? null
                    : Border.all(color: SaberColors.border),
              ),
              child: Icon(
                Icons.chevron_right,
                size: 18,
                color: utama
                    ? SaberColors.onPrimary
                    : SaberColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
