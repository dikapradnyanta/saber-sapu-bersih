import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/screens/petugas/detail_laporan_petugas_page.dart';
import 'package:saber/screens/warga/widgets/report_row.dart';
import 'package:saber/services/local/penyimpanan_lokal.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/state/saber_state.dart';
import 'package:saber/widgets.dart';
import 'filter_status.dart';
import 'widgets/filter_tabs.dart';

/// Riwayat laporan milik warga dengan pola offline-first, lazy sync, & optimistic UI.
class RiwayatLaporanPage extends StatefulWidget {
  const RiwayatLaporanPage({super.key});

  @override
  State<RiwayatLaporanPage> createState() => _RiwayatLaporanPageState();
}

class _RiwayatLaporanPageState extends State<RiwayatLaporanPage> {
  final PenyimpananLokal _lokal = const PenyimpananLokal();
  FilterStatus _filter = FilterStatus.semua;

  List<Report> _semua = const <Report>[];
  SaberRepository? _repo;
  StreamSubscription<void>? _langgananLaporan;

  bool _cocok(ReportStatus status) => switch (_filter) {
    FilterStatus.semua => true,
    FilterStatus.proses =>
      status == ReportStatus.dilaporkan ||
      status == ReportStatus.diverifikasi ||
      status == ReportStatus.diangkut,
    FilterStatus.selesai => status == ReportStatus.selesai,
    FilterStatus.ditolak => status == ReportStatus.ditolak,
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SaberRepository repo = SaberScope.of(context);
    if (_repo != repo) {
      _repo = repo;
      _langgananLaporan?.cancel();
      _langgananLaporan = repo.watchLaporan().listen((_) {
        _sinkronkanDiLatar();
      });
      _muatOfflineLaluOnline();
    }
  }

  @override
  void dispose() {
    _langgananLaporan?.cancel();
    super.dispose();
  }

  SaberState? _bacaStateGlobal() {
    try {
      return context.read<SaberState>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  static List<Report> _urutTerbaru(Iterable<Report> sumber) =>
      List<Report>.of(sumber)
        ..sort((Report a, Report b) => b.dibuatPada.compareTo(a.dibuatPada));

  /// Muat cache lokal secara non-blocking (offline-first), lalu sinkronkan online di latar.
  Future<void> _muatOfflineLaluOnline() async {
    unawaited(_muatCacheJikaKosong());
    await _sinkronkanDiLatar();
  }

  Future<void> _muatCacheJikaKosong() async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;
    final List<Report> cache = await _lokal.bacaLaporan();
    final List<Report> milikSaya = _urutTerbaru(
      cache.where((Report r) => r.pelaporId == repo.idPengguna),
    );
    if (milikSaya.isNotEmpty && _semua.isEmpty && mounted) {
      setState(() => _semua = milikSaya);
    }
  }

  /// Sinkronisasi latar belakang ke server tanpa menghapus data tampil saat offline.
  Future<void> _sinkronkanDiLatar() async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;

    try {
      final List<Report> hasil = _urutTerbaru(
        await repo.laporanSaya(repo.idPengguna),
      );
      if (!mounted) return;
      setState(() => _semua = hasil);
      unawaited(_simpanCacheMilikSaya(hasil));
    } on Exception {
      // Pertahankan data cache lokal jika jaringan bermasalah.
    }
  }

  Future<void> _simpanCacheMilikSaya(List<Report> milikSaya) async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;
    final List<Report> cache = await _lokal.bacaLaporan();
    final List<Report> lainnya = cache
        .where((Report r) => r.pelaporId != repo.idPengguna)
        .toList();
    await _lokal.simpanLaporan(<Report>[...milikSaya, ...lainnya]);
  }

  Future<void> _segarkan() async {
    final SaberState? stateGlobal = _bacaStateGlobal();
    if (stateGlobal != null) {
      await stateGlobal.sinkronkanDiLatar();
    }
    await _sinkronkanDiLatar();
  }

  /// Tampilkan konfirmasi, lalu hapus laporan secara optimistik (rollback jika gagal).
  Future<void> _konfirmasiHapus(Report laporan) async {
    final bool? agreed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text('Hapus laporan?'),
        content: Text(
          'Laporan "${laporan.alamat ?? laporan.keterangan}" akan dihapus '
          'permanen dan tidak bisa dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (agreed != true || !mounted) return;

    final List<Report> sebelum = _semua;
    setState(() {
      _semua = _semua.where((Report r) => r.id != laporan.id).toList();
    });
    unawaited(_lokal.hapusLaporan(laporan.id));

    try {
      final SaberState? stateGlobal = _bacaStateGlobal();
      if (stateGlobal != null) {
        await stateGlobal.hapusLaporan(laporan.id);
      } else {
        await SaberScope.of(context).hapusLaporan(laporan.id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan dihapus.')),
      );
    } on Exception {
      if (!mounted) return;
      setState(() => _semua = sebelum);
      unawaited(_simpanCacheMilikSaya(sebelum));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus laporan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    SaberState? stateGlobal;
    try {
      stateGlobal = context.watch<SaberState>();
    } on ProviderNotFoundException {
      stateGlobal = null;
    }
    final String idPengguna = SaberScope.of(context).idPengguna;
    final List<Report> sumber = stateGlobal != null
        ? _urutTerbaru(
            stateGlobal.laporan.where((Report r) => r.pelaporId == idPengguna),
          )
        : _semua;
    final List<Report> semua = sumber.isNotEmpty ? sumber : _semua;
    final List<Report> laporan =
        semua.where((Report r) => _cocok(r.status)).toList();
    final int poin = semua
        .where((Report r) => r.status == ReportStatus.selesai)
        .length;

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Riwayat Laporan',
            subjudul:
                '${semua.length} laporan · +${poin * 10} poin terkumpul',
            trailing: SaberHeaderIconButton(
              ikon: Icons.notifications_none,
              onPressed: () {},
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
              SaberSpacing.pageMargin,
              0,
            ),
            child: FilterTabs(
              filter: _filter,
              onUbah: (FilterStatus f) => setState(() => _filter = f),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              color: SaberColors.primary,
              onRefresh: _segarkan,
              child: laporan.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: const [
                        SizedBox(height: 80),
                        SaberEmptyState(
                          judul: 'Belum ada laporan',
                          deskripsi:
                              'Laporan yang kamu kirim akan muncul di sini beserta statusnya.',
                          ikon: Icons.assignment_outlined,
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(
                        SaberSpacing.pageMargin,
                        SaberSpacing.sm,
                        SaberSpacing.pageMargin,
                        SaberSpacing.xl,
                      ),
                      itemCount: laporan.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        color: SaberColors.border,
                      ),
                      itemBuilder: (BuildContext context, int i) => SaberReportRow(
                        laporan: laporan[i],
                        denganChevron: true,
                        onHapus: () => _konfirmasiHapus(laporan[i]),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => DetailLaporanPetugasPage(
                              laporan: laporan[i],
                              peranPengguna: SaberScope.of(context)
                                      .penggunaSaatIni
                                      ?.role ??
                                  UserRole.warga,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
