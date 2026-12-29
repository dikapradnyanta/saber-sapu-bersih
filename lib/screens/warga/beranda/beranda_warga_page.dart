import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/screens/petugas/detail_laporan_petugas_page.dart';
import 'package:saber/screens/warga/widgets/report_row.dart';
import 'package:saber/services/local/penyimpanan_lokal.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/state/saber_state.dart';
import 'package:saber/widgets.dart';
import 'widgets/banner_kampanye.dart';
import 'widgets/header_lokasi.dart';
import 'widgets/layanan_tile.dart';

/// Beranda warga: lokasi, kampanye, layanan cepat, dan laporan terdekat.
class BerandaWargaPage extends StatefulWidget {
  const BerandaWargaPage({super.key, this.onBukaTab});

  /// Dipakai untuk membuka tab lain di navigasi bawah, contoh tab Profil.
  final void Function(int indeks)? onBukaTab;

  @override
  State<BerandaWargaPage> createState() => _BerandaWargaPageState();
}

class _BerandaWargaPageState extends State<BerandaWargaPage> {
  final PenyimpananLokal _lokal = const PenyimpananLokal();
  SaberRepository? _repo;
  StreamSubscription<void>? _langganan;
  List<Report> _laporanCadangan = const <Report>[];
  bool _pakaiStateGlobal = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SaberRepository repo = SaberScope.of(context);
    final SaberState? stateGlobal = _bacaStateGlobal();
    _pakaiStateGlobal = stateGlobal != null;

    if (stateGlobal != null) {
      if (_repo != repo) {
        _repo = repo;
        if (stateGlobal.laporan.isEmpty) {
          stateGlobal.muatLaporan();
        }
      }
      return;
    }

    if (_repo != repo) {
      _repo = repo;
      _langganan?.cancel();
      _langganan = repo.watchLaporan().listen((_) => _sinkronkanCadangan());
      _muatOfflineLaluOnline();
    }
  }

  SaberState? _bacaStateGlobal() {
    try {
      return context.read<SaberState>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  Future<void> _muatOfflineLaluOnline() async {
    unawaited(_muatCacheJikaKosong());
    await _sinkronkanCadangan();
  }

  Future<void> _muatCacheJikaKosong() async {
    final List<Report> cache = await _lokal.bacaLaporan();
    if (cache.isNotEmpty && _laporanCadangan.isEmpty && mounted) {
      setState(() => _laporanCadangan = _urutTerbaru(cache));
    }
  }

  Future<void> _sinkronkanCadangan() async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;
    try {
      final List<Report> hasil = _urutTerbaru(await repo.daftarLaporan());
      if (!mounted) return;
      setState(() => _laporanCadangan = hasil);
      unawaited(_lokal.simpanLaporan(hasil));
    } on Exception {
      // Tetap tampilkan data cache offline saat jaringan bermasalah.
    }
  }

  Future<void> _segarkan() async {
    final SaberState? stateGlobal = _bacaStateGlobal();
    if (stateGlobal != null) {
      await stateGlobal.sinkronkanDiLatar();
      return;
    }
    await _sinkronkanCadangan();
  }

  static List<Report> _urutTerbaru(List<Report> sumber) =>
      List<Report>.of(sumber)
        ..sort((Report a, Report b) => b.dibuatPada.compareTo(a.dibuatPada));

  @override
  void dispose() {
    _langganan?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);
    final List<Report> laporan = _pakaiStateGlobal
        ? context.watch<SaberState>().laporan
        : _laporanCadangan;

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          HeaderLokasi(
            onNotifikasi: () =>
                Navigator.of(context).pushNamed(SaberRoutes.notifikasi),
          ),
          Expanded(
            child: RefreshIndicator(
              color: SaberColors.primary,
              onRefresh: _segarkan,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SaberSectionTitle(
                      besar: true,
                      aksiWarna: SaberColors.primaryDark,
                      judul: 'Kampanye Bersih',
                      aksi: 'Lihat semua',
                      onAksi: () => Navigator.of(context)
                          .pushNamed(SaberRoutes.formLaporan),
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    BannerKampanye(
                      onTap: () => Navigator.of(context)
                          .pushNamed(SaberRoutes.formLaporan),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    SaberSectionTitle(
                      besar: true,
                      aksiWarna: SaberColors.primaryDark,
                      judul: 'Layanan',
                      aksi: 'Lihat semua',
                      onAksi: () =>
                          Navigator.of(context).pushNamed(SaberRoutes.peta),
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: LayananTile(
                            assetPath: 'assets/img/saber_svc_report.svg',
                            label: 'Lapor',
                            onTap: () => Navigator.of(context)
                                .pushNamed(SaberRoutes.formLaporan),
                          ),
                        ),
                        const SizedBox(width: SaberSpacing.md),
                        Expanded(
                          child: LayananTile(
                            assetPath: 'assets/img/saber_svc_map.svg',
                            label: 'Peta Titik',
                            onTap: () =>
                                Navigator.of(context).pushNamed(SaberRoutes.peta),
                          ),
                        ),
                        const SizedBox(width: SaberSpacing.md),
                        Expanded(
                          child: LayananTile(
                            assetPath: 'assets/img/saber_svc_points.svg',
                            label: 'Poin Saya',
                            onTap: () => widget.onBukaTab?.call(3),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    SaberSectionTitle(
                      besar: true,
                      aksiWarna: SaberColors.primaryDark,
                      judul: 'Laporan Terdekat',
                      aksi: 'Lihat semua',
                      onAksi: () => widget.onBukaTab?.call(1),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    if (laporan.isEmpty)
                      const SaberEmptyState(
                        judul: 'Belum ada laporan',
                        deskripsi:
                            'Laporan yang kamu buat dan laporan di sekitarmu akan muncul di sini.',
                        ikon: Icons.report_gmailerrorred_outlined,
                      )
                    else
                      ...laporan.take(3).map(
                        (Report r) => SaberReportRow(
                          laporan: r,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => DetailLaporanPetugasPage(
                                laporan: r,
                                peranPengguna:
                                    repo.penggunaSaatIni?.role ?? UserRole.warga,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
