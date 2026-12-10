import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/status_style.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';
import '../../../domain/report_status.dart';
import 'detail_laporan_page.dart';

/// Filter status di daftar laporan.
enum _Filter { semua, proses, selesai, ditolak }

/// Riwayat laporan milik warga.
class RiwayatLaporanPage extends StatefulWidget {
  const RiwayatLaporanPage({super.key});

  @override
  State<RiwayatLaporanPage> createState() => _RiwayatLaporanPageState();
}

class _RiwayatLaporanPageState extends State<RiwayatLaporanPage> {
  _Filter _filter = _Filter.semua;

  bool _cocok(ReportStatus status) => switch (_filter) {
    _Filter.semua => true,
    _Filter.proses =>
      status == ReportStatus.dilaporkan ||
      status == ReportStatus.diverifikasi ||
      status == ReportStatus.diangkut,
    _Filter.selesai => status == ReportStatus.selesai,
    _Filter.ditolak => status == ReportStatus.ditolak,
  };

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<List<Report>>(
        future: repo.laporanSaya('warga-1'),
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
                subjudul: '${semua.length} laporan · +${poin * 10} poin terkumpul',
                trailing: SaberHeaderIconButton(
                  ikon: Icons.notifications_none,
                  onPressed: () {},
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SaberSpacing.pageMargin,
                  SaberSpacing.lg,
                  SaberSpacing.pageMargin,
                  0,
                ),
                child: _FilterTabs(
                  filter: _filter,
                  onUbah: (_Filter f) => setState(() => _filter = f),
                ),
              ),
              Expanded(
                child: laporan.isEmpty
                    ? const SaberEmptyState(
                        judul: 'Belum ada laporan',
                        deskripsi: 'Laporan yang kamu kirim akan muncul di sini beserta statusnya.',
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
                        separatorBuilder: (_, __) => const Divider(height: 1, color: SaberColors.border),
                        itemBuilder: (BuildContext context, int i) =>
                            _BarisRiwayat(laporan: laporan[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tab filter status.
class _FilterTabs extends StatelessWidget {
  const _FilterTabs({required this.filter, required this.onUbah});

  final _Filter filter;
  final ValueChanged<_Filter> onUbah;

  @override
  Widget build(BuildContext context) {
    final List<_TabItem> tab = const [
      _TabItem(_Filter.semua, 'Semua'),
      _TabItem(_Filter.proses, 'Proses'),
      _TabItem(_Filter.selesai, 'Selesai'),
      _TabItem(_Filter.ditolak, 'Ditolak'),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        children: tab.map((_TabItem item) {
          final bool aktif = item.filter == filter;
          return Expanded(
            child: GestureDetector(
              onTap: () => onUbah(item.filter),
              child: Container(
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: aktif ? SaberColors.primaryDark : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.label,
                  style: SaberTypography.labelSm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: aktif ? SaberColors.onPrimary : SaberColors.textVariant,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Satu tab filter.
class _TabItem {
  const _TabItem(this.filter, this.label);

  final _Filter filter;
  final String label;
}

/// Baris laporan di riwayat.
class _BarisRiwayat extends StatelessWidget {
  const _BarisRiwayat({required this.laporan});

  final Report laporan;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DetailLaporanPage(laporan: laporan),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    laporan.keterangan.isEmpty ? 'Laporan sampah' : laporan.keterangan,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SaberTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SaberColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatTanggalJam(laporan.dibuatPada),
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusHint(laporan.status),
                    style: SaberTypography.labelSm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: statusColor(laporan.status),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: SaberSpacing.md),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: SaberColors.surfaceContainer,
                borderRadius: BorderRadius.circular(SaberRadius.sm),
                border: Border.all(color: SaberColors.primaryTint),
              ),
              child: const Icon(Icons.chevron_right, size: 20, color: SaberColors.primaryDark),
            ),
          ],
        ),
      ),
    );
  }
}
