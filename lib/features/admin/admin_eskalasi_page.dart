import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/formatters.dart';
import '../../core/status_style.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repository_scope.dart';
import '../../domain/overdue.dart';
import '../../domain/report_status.dart';
import 'admin_widgets.dart';

/// Peta titik yang perlu eskalasi: laporan lewat SLA dan laporan diangkut.
///
/// Sesuai desain Stitch "Peta Eskalasi Admin".
class AdminEskalasiPage extends StatefulWidget {
  const AdminEskalasiPage({super.key});

  @override
  State<AdminEskalasiPage> createState() => _AdminEskalasiPageState();
}

class _AdminEskalasiPageState extends State<AdminEskalasiPage> {
  late final Future<List<Report>> _laporan = _muat();
  String _filter = 'Semua';

  Future<List<Report>> _muat() => SaberScope.of(context).daftarLaporan();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Report>>(
      future: _laporan,
      builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final List<Report> semua = snapshot.data!;
        final DateTime now = DateTime.now();
        final List<Report> terlambat = semua
            .where((Report r) =>
                isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status))
            .toList();
        final List<Report> diangkut = semua
            .where((Report r) => r.status == ReportStatus.diangkut)
            .toList();
        final List<Report> tampil = switch (_filter) {
          'Terlambat' => terlambat,
          'Diangkut' => diangkut,
          _ => [...terlambat, ...diangkut],
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AdminPageHeader(
              judul: 'Peta Eskalasi',
              deskripsi: 'Pantau titik laporan terlambat (>48 jam) dan posisi armada petugas.',
              aksi: [
                Wrap(
                  spacing: SaberSpacing.sm,
                  children: [
                    ChoiceChip(
                      label: Text('Semua (${terlambat.length + diangkut.length})'),
                      selected: _filter == 'Semua',
                      onSelected: (_) => setState(() => _filter = 'Semua'),
                    ),
                    ChoiceChip(
                      label: Text('Terlambat (${terlambat.length})'),
                      selected: _filter == 'Terlambat',
                      onSelected: (_) => setState(() => _filter = 'Terlambat'),
                    ),
                    ChoiceChip(
                      label: Text('Diangkut (${diangkut.length})'),
                      selected: _filter == 'Diangkut',
                      onSelected: (_) => setState(() => _filter = 'Diangkut'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: SaberSpacing.xl),
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final Widget peta = _Peta(laporan: tampil);
                final Widget detail = _DetailTitik(
                  laporan: tampil.isEmpty ? null : tampil.first,
                );
                if (c.maxWidth < 1000) {
                  return Column(
                    children: [
                      peta,
                      const SizedBox(height: SaberSpacing.lg),
                      detail,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 8, child: peta),
                    const SizedBox(width: SaberSpacing.lg),
                    Expanded(flex: 4, child: detail),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _Peta extends StatelessWidget {
  const _Peta({required this.laporan});

  final List<Report> laporan;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SizedBox(
            height: 420,
            child: FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(-8.6894, 115.2281),
                initialZoom: 12,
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
                        width: 28,
                        height: 28,
                        child: Icon(
                          r.status == ReportStatus.diangkut
                              ? Icons.local_shipping
                              : Icons.warning_amber_rounded,
                          color: r.status == ReportStatus.diangkut
                              ? SaberColors.statusDiangkut
                              : SaberColors.statusTerlambat,
                          size: 26,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.md),
            child: Row(
              children: [
                const AdminChip(
                  label: 'Terlambat (>48j)',
                  warna: SaberColors.statusTerlambat,
                ),
                const SizedBox(width: 8),
                const AdminChip(
                  label: 'Sedang Diangkut',
                  warna: SaberColors.statusDiangkut,
                ),
                const Spacer(),
                Text(
                  'Denpasar Selatan · Live',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTitik extends StatelessWidget {
  const _DetailTitik({required this.laporan});

  final Report? laporan;

  @override
  Widget build(BuildContext context) {
    final Report? r = laporan;
    if (r == null) {
      return const AdminCard(child: Text('Belum ada titik yang perlu eskalasi.'));
    }
    final DateTime now = DateTime.now();
    final Duration usia = now.difference(r.dibuatPada);
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  nomorTiket(r.id),
                  style: SaberTypography.monoMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              AdminChip(
                label: '${usia.inHours} jam',
                warna: isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status)
                    ? SaberColors.statusTerlambat
                    : statusColor(r.status),
                ikon: Icons.schedule,
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.md),
          Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SaberColors.surfaceContainer,
              borderRadius: BorderRadius.circular(SaberRadius.sm),
              border: Border.all(color: SaberColors.border),
            ),
            child: const Center(
              child: Icon(
                Icons.photo_camera_back_outlined,
                size: 34,
                color: SaberColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            r.alamat ?? r.keterangan,
            style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
          ),
          Text(
            r.keterangan,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: 6),
          Text(
            '${r.lat.toStringAsFixed(4)}, ${r.lon.toStringAsFixed(4)}',
            style: SaberTypography.monoMd.copyWith(color: SaberColors.textSecondary),
          ),
          const SizedBox(height: SaberSpacing.lg),
          SizedBox(
            width: double.infinity,
            child: AdminPrimaryButton(
              label: 'Tugaskan Petugas',
              ikon: Icons.send,
              onPressed: () {},
            ),
          ),
          const SizedBox(height: SaberSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: AdminOutlineButton(
              label: 'Lihat Detail Laporan',
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}
