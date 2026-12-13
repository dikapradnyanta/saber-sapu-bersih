import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../core/status_style.dart';import '../../data/repository_scope.dart';
import '../../domain/report_status.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';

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
          return const Center(child: CircularProgressIndicator());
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
                final Widget performa = _KartuPerforma(
                  laporan: laporan,
                  perBorough: perBorough,
                  tertinggi: tertinggi,
                );
                final Widget kanan = Column(
                  children: [
                    _KartuPeta(laporan: laporan),
                    const SizedBox(height: SaberSpacing.lg),
                    _KartuPetugasResponsif(laporan: laporan),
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

class _KartuPerforma extends StatelessWidget {
  const _KartuPerforma({
    required this.laporan,
    required this.perBorough,
    required this.tertinggi,
  });

  final List<Report> laporan;
  final Map<String, int> perBorough;
  final int tertinggi;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Performa per Kecamatan',
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              const AdminChip(label: 'Tuntas', warna: SaberColors.statusSelesai),
              const SizedBox(width: 6),
              const AdminChip(label: 'Proses', warna: SaberColors.statusDiangkut),
              const SizedBox(width: 6),
              const AdminChip(label: 'Terlambat', warna: SaberColors.statusTerlambat),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          for (final String borough in boroughDenpasar)
            Padding(
              padding: const EdgeInsets.only(bottom: SaberSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          borough,
                          style: SaberTypography.titleMd.copyWith(
                            color: SaberColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        '${perBorough[borough] ?? 0} laporan',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: tertinggi == 0 ? 0 : (perBorough[borough] ?? 0) / tertinggi,
                      minHeight: 8,
                      backgroundColor: SaberColors.primaryTint,
                      color: SaberColors.primary,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _KartuPeta extends StatelessWidget {
  const _KartuPeta({required this.laporan});

  final List<Report> laporan;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Peta Sebaran Titik Panas',
                    style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                  ),
                ),
                Text(
                  'Kota Denpasar',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 260,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(-8.6894, 115.2281),
                initialZoom: 12,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.kelompok4.saber',
                ),
                MarkerLayer(
                  markers: [
                    for (final Report r in laporan)
                      Marker(
                        point: LatLng(r.lat, r.lon),
                        width: 24,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: statusColor(r.status),
                            shape: BoxShape.circle,
                            border: Border.all(color: SaberColors.surface, width: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KartuPetugasResponsif extends StatelessWidget {
  const _KartuPetugasResponsif({required this.laporan});

  final List<Report> laporan;

  @override
  Widget build(BuildContext context) {
    final Map<String, int> selesaiPerPetugas = <String, int>{};
    for (final Report r in laporan) {
      if (r.status == ReportStatus.selesai && r.petugasId != null) {
        selesaiPerPetugas[r.petugasId!] =
            (selesaiPerPetugas[r.petugasId!] ?? 0) + 1;
      }
    }
    final List<MapEntry<String, int>> urutan = selesaiPerPetugas.entries.toList()
      ..sort((MapEntry<String, int> a, MapEntry<String, int> b) =>
          b.value.compareTo(a.value));

    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Petugas Paling Responsif',
            style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: SaberSpacing.md),
          if (urutan.isEmpty)
            Text(
              'Belum ada laporan tuntas yang ditugaskan ke petugas.',
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            )
          else
            for (int i = 0; i < urutan.length && i < 5; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${i + 1}. ${urutan[i].key}',
                        style: SaberTypography.bodyMd.copyWith(
                          color: SaberColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '${urutan[i].value} tuntas',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textVariant,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
