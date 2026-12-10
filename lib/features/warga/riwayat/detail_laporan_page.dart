import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/status_style.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../domain/report_status.dart';

/// Detail satu laporan beserta progres penanganan.
class DetailLaporanPage extends StatelessWidget {
  const DetailLaporanPage({super.key, required this.laporan});

  final Report laporan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Detail Laporan',
            subjudul: '#${laporan.id.toUpperCase()}',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
            trailing: SaberHeaderIconButton(
              ikon: Icons.map_outlined,
              onPressed: () {},
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(SaberSpacing.pageMargin),
              children: [
                _KartuRingkasan(laporan: laporan),
                const SizedBox(height: SaberSpacing.xl),
                Text(
                  'Progres Penanganan',
                  style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                ),
                const SizedBox(height: SaberSpacing.md),
                _Linimasa(laporan: laporan),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu ringkasan laporan.
class _KartuRingkasan extends StatelessWidget {
  const _KartuRingkasan({required this.laporan});

  final Report laporan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x0F1F2937), blurRadius: 20, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            statusHint(laporan.status),
            style: SaberTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: statusColor(laporan.status),
            ),
          ),
          const SizedBox(height: SaberSpacing.sm),
          Text(
            laporan.keterangan.isEmpty ? 'Laporan sampah liar' : laporan.keterangan,
            style: SaberTypography.titleMd.copyWith(
              fontWeight: FontWeight.w600,
              color: SaberColors.textPrimary,
            ),
          ),
          const SizedBox(height: SaberSpacing.xs),
          Text(
            '${laporan.lat.toStringAsFixed(4)}, ${laporan.lon.toStringAsFixed(4)}',
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.xs),
          Text(
            formatTanggalJam(laporan.dibuatPada),
            style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
          ),
        ],
      ),
    );
  }
}

/// Linimasa status laporan.
class _Linimasa extends StatelessWidget {
  const _Linimasa({required this.laporan});

  final Report laporan;

  @override
  Widget build(BuildContext context) {
    const List<(ReportStatus, String, IconData)> tahap = [
      (ReportStatus.dilaporkan, 'Dilaporkan', Icons.check),
      (ReportStatus.diverifikasi, 'Diverifikasi Petugas', Icons.verified_outlined),
      (ReportStatus.diangkut, 'Diangkut Armada', Icons.local_shipping_outlined),
      (ReportStatus.selesai, 'Selesai', Icons.done_all),
    ];

    return Column(
      children: tahap.map((tahap) {
        final bool selesai = laporan.status.index >= tahap.$1.index;
        final bool ditolak = laporan.status == ReportStatus.ditolak;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: selesai && !ditolak
                    ? SaberColors.primary
                    : SaberColors.surfaceContainer,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selesai && !ditolak ? SaberColors.primary : SaberColors.border,
                ),
              ),
              child: Icon(
                tahap.$3,
                size: 16,
                color: selesai && !ditolak
                    ? SaberColors.onPrimary
                    : SaberColors.textVariant,
              ),
            ),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tahap.$2,
                    style: SaberTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: selesai ? SaberColors.textPrimary : SaberColors.textVariant,
                    ),
                  ),
                  Text(
                    selesai && tahap.$1 == laporan.status
                        ? formatTanggalJam(laporan.dibuatPada)
                        : selesai
                            ? 'Selesai ditangani petugas'
                            : 'Menunggu',
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
