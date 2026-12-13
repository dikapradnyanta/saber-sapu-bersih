import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/formatters.dart';
import '../../core/status_style.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repository_scope.dart';
import '../../domain/overdue.dart';
import '../../domain/report_status.dart';
import 'admin_stats.dart';
import 'admin_widgets.dart';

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
          return const Center(child: CircularProgressIndicator());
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
            _BarisFilter(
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
                final Widget tabel = _TabelLaporan(
                  laporan: laporan,
                  terpilih: terpilih?.id,
                  onPilih: (String id) => setState(() => _terpilih = id),
                );
                final Widget detail = _InspectorLaporan(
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

class _BarisFilter extends StatelessWidget {
  const _BarisFilter({
    required this.filter,
    required this.borough,
    required this.laporan,
    required this.onFilter,
    required this.onBorough,
  });

  final String filter;
  final String borough;
  final List<Report> laporan;
  final ValueChanged<String> onFilter;
  final ValueChanged<String> onBorough;

  @override
  Widget build(BuildContext context) {
    final int perlu = laporan
        .where((Report r) =>
            r.status == ReportStatus.dilaporkan ||
            r.status == ReportStatus.diverifikasi)
        .length;
    final int diproses =
        laporan.where((Report r) => r.status == ReportStatus.diangkut).length;
    final int selesai =
        laporan.where((Report r) => r.status == ReportStatus.selesai).length;

    final List<(String, int)> tabs = [
      ('Semua', laporan.length),
      ('Perlu Tindakan', perlu),
      ('Diproses', diproses),
      ('Selesai', selesai),
    ];

    return Wrap(
      spacing: SaberSpacing.md,
      runSpacing: SaberSpacing.md,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (String label, int jumlah) in tabs)
          ChoiceChip(
            label: Text('$label ($jumlah)'),
            selected: filter == label,
            onSelected: (_) => onFilter(label),
          ),
        DropdownButton<String>(
          value: borough,
          underline: const SizedBox.shrink(),
          borderRadius: BorderRadius.circular(SaberRadius.sm),
          items: [
            'Semua Kecamatan',
            ...boroughDenpasar,
          ]
              .map((String b) => DropdownMenuItem<String>(value: b, child: Text(b)))
              .toList(),
          onChanged: (String? v) {
            if (v != null) onBorough(v);
          },
        ),
      ],
    );
  }
}

class _TabelLaporan extends StatelessWidget {
  const _TabelLaporan({
    required this.laporan,
    required this.terpilih,
    required this.onPilih,
  });

  final List<Report> laporan;
  final String? terpilih;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AdminTableHead(judul: ['Lokasi & Kode', 'Status', 'Petugas']),
          if (laporan.isEmpty)
            Padding(
              padding: const EdgeInsets.all(SaberSpacing.xl),
              child: Text(
                'Tidak ada laporan pada filter ini.',
                style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
              ),
            )
          else
            for (final Report r in laporan.take(50))
              AdminTableRow(
                sel: r.id == terpilih,
                onTap: () => onPilih(r.id),
                judul: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.alamat ?? r.keterangan,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SaberTypography.titleMd.copyWith(
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${nomorTiket(r.id)} · ${boroughDariTitik(r.lat, r.lon)} · ${formatWaktuRelatif(r.dibuatPada)}',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textVariant,
                      ),
                    ),
                  ],
                ),
                kolom: [
                  AdminChip(
                    label: isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status)
                        ? 'Terlambat'
                        : statusLabel(r.status),
                    warna: isOverdue(dibuatPada: r.dibuatPada, now: now, status: r.status)
                        ? SaberColors.statusTerlambat
                        : statusColor(r.status),
                    ikon: Icons.schedule,
                  ),
                  Text(
                    r.petugasId == null ? 'Belum ada' : 'Ditugaskan',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Menampilkan ${laporan.length.clamp(0, 50)} dari ${laporan.length} laporan',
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

class _InspectorLaporan extends StatefulWidget {
  const _InspectorLaporan({required this.laporan, required this.onRefresh});

  final Report? laporan;
  final VoidCallback onRefresh;

  @override
  State<_InspectorLaporan> createState() => _InspectorLaporanState();
}

class _InspectorLaporanState extends State<_InspectorLaporan> {
  String? _petugasTerpilih;
  bool _mengirim = false;

  @override
  Widget build(BuildContext context) {
    final Report? r = widget.laporan;
    if (r == null) {
      return const AdminCard(
        child: Text('Pilih satu laporan untuk melihat detailnya.'),
      );
    }
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  r.alamat ?? r.keterangan,
                  style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              AdminChip(
                label: statusLabel(r.status),
                warna: statusColor(r.status),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${nomorTiket(r.id)} · ${formatTanggalJam(r.dibuatPada)}',
            style: SaberTypography.monoMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.lg),
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: SaberColors.surfaceContainer,
              borderRadius: BorderRadius.circular(SaberRadius.sm),
              border: Border.all(color: SaberColors.border),
            ),
            child: Center(
              child: Icon(
                Icons.photo_camera_back_outlined,
                size: 36,
                color: SaberColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: SaberSpacing.md),
          Text(
            r.keterangan,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.lg),
          FutureBuilder<List<Profile>>(
            future: SaberScope.of(context).daftarProfil(),
            builder: (BuildContext context, AsyncSnapshot<List<Profile>> snapshot) {
              final List<Profile> petugas = (snapshot.data ?? const <Profile>[])
                  .where((Profile p) => p.role == UserRole.petugas)
                  .toList();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tugaskan Petugas Terdekat',
                    style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
                  ),
                  const SizedBox(height: SaberSpacing.sm),
                  DropdownButtonFormField<String>(
                    value: _petugasTerpilih,
                    isExpanded: true,
                    items: [
                      for (final Profile p in petugas)
                        DropdownMenuItem<String>(value: p.id, child: Text(p.nama)),
                    ],
                    onChanged: (String? v) => setState(() => _petugasTerpilih = v),
                  ),
                  const SizedBox(height: SaberSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: AdminPrimaryButton(
                          label: 'Kirim Penugasan',
                          onPressed: _petugasTerpilih == null || _mengirim
                              ? null
                              : () => _kirim(),
                        ),
                      ),
                      const SizedBox(width: SaberSpacing.sm),
                      AdminOutlineButton(
                        label: 'Tolak',
                        warna: SaberColors.statusTerlambat,
                        onPressed: () => _ubahStatus(ReportStatus.ditolak),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _kirim() async {
    final Report r = widget.laporan!;
    setState(() => _mengirim = true);
    await SaberScope.of(context).tugaskanPetugas(
      laporanId: r.id,
      petugasId: _petugasTerpilih!,
    );
    if (!mounted) return;
    setState(() => _mengirim = false);
    widget.onRefresh();
  }

  Future<void> _ubahStatus(ReportStatus status) async {
    final Report r = widget.laporan!;
    try {
      await SaberScope.of(context).ubahStatus(r.id, status);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Status tidak bisa diubah dari tahap ini.')),
      );
      return;
    }
    widget.onRefresh();
  }
}
