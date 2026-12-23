import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/domain/report_status.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';
import 'widgets/admin_laporan_masuk_baris_filter.dart';
import 'widgets/admin_laporan_masuk_inspector.dart';
import 'widgets/admin_laporan_masuk_tabel.dart';

/// Daftar laporan yang masuk, dengan inspector di kanan.
///
/// Sesuai desain Stitch "Laporan Masuk Admin": filter status, tabel laporan,
/// lalu panel detail untuk menugaskan petugas.
class AdminLaporanMasukPage extends StatefulWidget {
  const AdminLaporanMasukPage({super.key});

  @override
  State<AdminLaporanMasukPage> createState() => _AdminLaporanMasukPageState();
}

class _AdminLaporanMasukPageState extends State<AdminLaporanMasukPage> {
  late Future<List<Report>> _laporan = _muat();
  String _filter = 'Semua';
  String _borough = 'Semua Kecamatan';
  String? _terpilih;

  Future<List<Report>> _muat() => SaberScope.of(context).daftarLaporan();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Report>>(
      future: _laporan,
      builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
        if (!snapshot.hasData) {
          return const SaberLoading();
        }
        final List<Report> semua = snapshot.data!;
        final List<Report> laporan = _tapis(semua);
        final Report? terpilih = laporan.where((Report r) => r.id == _terpilih).firstOrNull ??
            (laporan.isEmpty ? null : laporan.first);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              judul: 'Laporan Masuk',
              deskripsi:
                  'Pilih laporan di sebelah kiri untuk meninjau foto dan menugaskan petugas.',
              aksi: [
                AdminOutlineButton(
                  label: 'Ekspor CSV',
                  ikon: Icons.download_outlined,
                  onPressed: () => _eksporCsv(laporan),
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            LaporanMasukBarisFilter(
              filter: _filter,
              borough: _borough,
              laporan: semua,
              onFilter: (String v) => setState(() {
                _filter = v;
                _terpilih = null;
              }),
              onBorough: (String v) => setState(() {
                _borough = v;
                _terpilih = null;
              }),
            ),
            const SizedBox(height: SaberSpacing.lg),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final Widget tabel = LaporanMasukTabel(
                  laporan: laporan,
                  terpilih: terpilih?.id,
                  onPilih: (String id) => setState(() => _terpilih = id),
                );
                final Widget detail = LaporanMasukInspector(
                  laporan: terpilih,
                  onRefresh: () => setState(() => _laporan = _muat()),
                );
                if (c.maxWidth < 1000) {
                  return Column(
                    children: [
                      tabel,
                      const SizedBox(height: SaberSpacing.lg),
                      detail,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: tabel),
                    const SizedBox(width: SaberSpacing.lg),
                    Expanded(flex: 5, child: detail),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  List<Report> _tapis(List<Report> semua) {
    return semua.where((Report r) {
      final bool cocokFilter = switch (_filter) {
        'Perlu Tindakan' =>
          r.status == ReportStatus.dilaporkan || r.status == ReportStatus.diverifikasi,
        'Diproses' => r.status == ReportStatus.diangkut,
        'Selesai' => r.status == ReportStatus.selesai,
        _ => true,
      };
      final bool cocokBorough = _borough == 'Semua Kecamatan' ||
          boroughDariTitik(r.lat, r.lon) == _borough;
      return cocokFilter && cocokBorough;
    }).toList();
  }

  Future<void> _eksporCsv(List<Report> laporan) async {
    final StringBuffer buf = StringBuffer('kode,alamat,status,petugas\n');
    for (final Report r in laporan) {
      buf.writeln(
        '${nomorTiket(r.id)},${r.alamat ?? r.keterangan},${statusLabel(r.status)},${r.petugasId ?? ''}',
      );
    }
    await Clipboard.setData(ClipboardData(text: buf.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${laporan.length} laporan disalin sebagai CSV ke clipboard.')),
    );
  }
}
