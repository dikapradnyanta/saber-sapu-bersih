import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/screens/petugas/detail_laporan_petugas_page.dart';
import 'filter_status.dart';
import 'widgets/filter_tabs.dart';
import 'package:saber/screens/warga/widgets/report_row.dart';

/// Riwayat laporan milik warga.
class RiwayatLaporanPage extends StatefulWidget {
  const RiwayatLaporanPage({super.key});

  @override
  State<RiwayatLaporanPage> createState() => _RiwayatLaporanPageState();
}

class _RiwayatLaporanPageState extends State<RiwayatLaporanPage> {
  FilterStatus _filter = FilterStatus.semua;

  /// Future daftar laporan, dibuat ulang setiap kali data berubah.
  Future<List<Report>>? _future;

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
    _future ??= _muatLaporan();
  }

  Future<List<Report>> _muatLaporan() {
    final SaberRepository repo = SaberScope.of(context);
    return repo.laporanSaya(repo.idPengguna);
  }

  /// Tampilkan konfirmasi, lalu hapus laporan yang dipilih.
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

    try {
      await SaberScope.of(context).hapusLaporan(laporan.id);
      if (!mounted) return;
      setState(() => _future = _muatLaporan());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan dihapus.')),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus laporan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<List<Report>>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
          final List<Report> semua = snapshot.data ?? const <Report>[];
          final List<Report> laporan =
              semua.where((Report r) => _cocok(r.status)).toList();
          final int poin = semua
              .where((Report r) => r.status == ReportStatus.selesai)
              .length;

          return Column(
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
                child: laporan.isEmpty
                    ? const SaberEmptyState(
                        judul: 'Belum ada laporan',
                        deskripsi:
                            'Laporan yang kamu kirim akan muncul di sini beserta statusnya.',
                        ikon: Icons.assignment_outlined,
                      )
                    : ListView.separated(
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
            ],
          );
        },
      ),
    );
  }
}

