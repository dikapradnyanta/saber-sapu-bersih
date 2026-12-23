import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';
import 'widgets/admin_analitik_kartu_performa.dart';
import 'widgets/admin_analitik_kartu_peta.dart';
import 'widgets/admin_analitik_kartu_petugas_responsif.dart';

/// Analitik wilayah: performa per kecamatan, peta titik panas, dan petugas
/// paling responsif.
///
/// Sesuai desain Stitch "Analitik Wilayah Admin".
class AdminAnalitikWilayahPage extends StatefulWidget {
  const AdminAnalitikWilayahPage({super.key});

  @override
  State<AdminAnalitikWilayahPage> createState() => _AdminAnalitikWilayahPageState();
}

class _AdminAnalitikWilayahPageState extends State<AdminAnalitikWilayahPage> {
  late final Future<List<Report>> _laporan = _muat();

  Future<List<Report>> _muat() => SaberScope.of(context).daftarLaporan();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Report>>(
      future: _laporan,
      builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
        if (!snapshot.hasData) {
          return const SaberLoading();
        }
        final List<Report> laporan = snapshot.data!;
        final AdminStats stats = hitungAdminStats(laporan: laporan);
        final Map<String, int> perBorough = laporanPerBorough(laporan);
        final int tertinggi = perBorough.values.fold<int>(1, (int a, int b) => b > a ? b : a);
        final String boroughTerpadat = perBorough.entries
            .reduce((MapEntry<String, int> a, MapEntry<String, int> b) =>
                b.value > a.value ? b : a)
            .key;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              judul: 'Analitik Wilayah',
              deskripsi:
                  'Distribusi titik sampah liar, kepatuhan SLA 48 jam, dan performa kecamatan.',
              aksi: [
                AdminOutlineButton(
                  label: 'Unduh Laporan',
                  ikon: Icons.download_outlined,
                  onPressed: () {},
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            AdminKpiGrid(
              kartu: [
                AdminKpiCard(
                  label: 'Kecamatan Terpadat',
                  nilai: boroughTerpadat,
                  keterangan: '${perBorough[boroughTerpadat]} laporan',
                ),
                AdminKpiCard(
                  label: 'Rata-rata Tuntas',
                  nilai: _durasi(stats.rataRespons),
                  keterangan: 'Target maksimal 48 jam',
                ),
                AdminKpiCard(
                  label: 'Kepatuhan SLA 48j',
                  nilai: '${_persenSla(stats)}%',
                  keterangan: 'Target minimal 90%',
                ),
                AdminKpiCard(
                  label: 'Warga Pelapor Aktif',
                  nilai: '${laporan.map((Report r) => r.pelaporId).toSet().length}',
                  keterangan: 'Warga yang pernah melapor',
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final Widget performa = AnalitikKartuPerforma(
                  laporan: laporan,
                  perBorough: perBorough,
                  tertinggi: tertinggi,
                );
                final Widget kanan = Column(
                  children: [
                    AnalitikKartuPeta(laporan: laporan),
                    const SizedBox(height: SaberSpacing.lg),
                    AnalitikKartuPetugasResponsif(laporan: laporan),
                  ],
                );
                if (c.maxWidth < 1000) {
                  return Column(
                    children: [
                      performa,
                      const SizedBox(height: SaberSpacing.lg),
                      kanan,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 7, child: performa),
                    const SizedBox(width: SaberSpacing.lg),
                    Expanded(flex: 5, child: kanan),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  static String _durasi(Duration? d) {
    if (d == null) return '--';
    return '${d.inHours}j ${(d.inMinutes % 60).toString().padLeft(2, '0')}m';
  }

  static int _persenSla(AdminStats stats) {
    if (stats.total == 0) return 0;
    return (((stats.total - stats.terlambat) / stats.total) * 100).round();
  }
}
