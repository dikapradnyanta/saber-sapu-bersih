import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/state/saber_state.dart';
import 'package:saber/widgets.dart';
import 'widgets/daftar_thumbnail_laporan.dart';
import 'widgets/petugas_notif_button.dart';

enum _FilterRiwayat { semua, tuntas, ditolak }

/// Layar Riwayat Tugas Petugas sesuai desain Stitch `Riwayat Tugas Petugas`.
///
/// Menampilkan laporan berstatus terminal ([ReportStatus.selesai] dan
/// [ReportStatus.ditolak]) dengan filter pill Semua / Tuntas / Ditolak.
class RiwayatTugasPetugasPage extends StatefulWidget {
  const RiwayatTugasPetugasPage({
    super.key,
    this.onTapLaporan,
    this.refreshToken = 0,
    this.sorotLaporanId,
  });

  final ValueChanged<Report>? onTapLaporan;
  final int refreshToken;
  final String? sorotLaporanId;

  @override
  State<RiwayatTugasPetugasPage> createState() =>
      _RiwayatTugasPetugasPageState();
}

class _RiwayatTugasPetugasPageState extends State<RiwayatTugasPetugasPage> {
  _FilterRiwayat _filter = _FilterRiwayat.semua;
  int _token = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_token != widget.refreshToken) {
      _token = widget.refreshToken;
      context.read<SaberState>().muatLaporan();
    }
  }

  Future<void> _muatUlang() async {
    await context.read<SaberState>().muatLaporan();
  }

  List<Report> _filterRiwayat(List<Report> semua) {
    final List<Report> terminal = semua
        .where((Report r) => isTerminalStatus(r.status))
        .toList()
      ..sort((Report a, Report b) {
        final DateTime wa = a.selesaiPada ?? a.dibuatPada;
        final DateTime wb = b.selesaiPada ?? b.dibuatPada;
        return wb.compareTo(wa);
      });

    return switch (_filter) {
      _FilterRiwayat.semua => terminal,
      _FilterRiwayat.tuntas =>
        terminal.where((Report r) => r.status == ReportStatus.selesai).toList(),
      _FilterRiwayat.ditolak =>
        terminal.where((Report r) => r.status == ReportStatus.ditolak).toList(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final SaberState state = context.watch<SaberState>();
    final int jumlahTuntas = state.laporan
        .where((Report r) => r.status == ReportStatus.selesai)
        .length;
    final String subjudul = state.sedangMemuat
        ? 'Memuat riwayat...'
        : '$jumlahTuntas laporan selesai ditangani';

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Riwayat Tugas',
            subjudul: subjudul,
            trailing: const PetugasNotifButton(),
          ),
          Expanded(child: _bangunIsi(state)),
        ],
      ),
    );
  }

  Widget _bangunIsi(SaberState state) {
    if (state.sedangMemuat && state.laporan.isEmpty) {
      return const SaberLoading(pesan: 'Memuat riwayat tugas...');
    }

    if (state.pesanError != null && state.laporan.isEmpty) {
      return SaberErrorState(
        judul: 'Tidak dapat memuat riwayat',
        pesan: state.pesanError!,
        onCobaLagi: _muatUlang,
      );
    }

    final List<Report> daftar = _filterRiwayat(state.laporan);

    return RefreshIndicator(
      color: SaberColors.primary,
      onRefresh: _muatUlang,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          SaberSpacing.pageMargin,
          SaberSpacing.xl,
          SaberSpacing.pageMargin,
          SaberSpacing.xl,
        ),
        children: [
          _TabFilterRiwayat(
            aktif: _filter,
            onPilih: (_FilterRiwayat f) => setState(() => _filter = f),
          ),
          const SizedBox(height: SaberSpacing.lg),
          if (daftar.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: SaberSpacing.xxl),
              child: SaberEmptyState(
                judul: 'Belum ada riwayat tugas',
                deskripsi:
                    'Laporan yang sudah selesai ditangani atau ditolak akan tampil di sini.',
                ikon: Icons.history,
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daftar.length,
              separatorBuilder: (_, __) => const Divider(
                height: 1,
                color: SaberColors.border,
              ),
              itemBuilder: (BuildContext context, int index) {
                final Report item = daftar[index];
                return _BarisRiwayat(
                  laporan: item,
                  disorot: item.id == widget.sorotLaporanId,
                  onTap: widget.onTapLaporan == null
                      ? null
                      : () => widget.onTapLaporan!(item),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _TabFilterRiwayat extends StatelessWidget {
  const _TabFilterRiwayat({required this.aktif, required this.onPilih});

  final _FilterRiwayat aktif;
  final ValueChanged<_FilterRiwayat> onPilih;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.xs),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        children: [
          _ItemTab(
            label: 'Semua',
            terpilih: aktif == _FilterRiwayat.semua,
            onTap: () => onPilih(_FilterRiwayat.semua),
          ),
          _ItemTab(
            label: 'Tuntas',
            terpilih: aktif == _FilterRiwayat.tuntas,
            onTap: () => onPilih(_FilterRiwayat.tuntas),
          ),
          _ItemTab(
            label: 'Ditolak',
            terpilih: aktif == _FilterRiwayat.ditolak,
            onTap: () => onPilih(_FilterRiwayat.ditolak),
          ),
        ],
      ),
    );
  }
}

class _ItemTab extends StatelessWidget {
  const _ItemTab({
    required this.label,
    required this.terpilih,
    required this.onTap,
  });

  final String label;
  final bool terpilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: terpilih ? SaberColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: SaberTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: terpilih ? SaberColors.onPrimary : SaberColors.textVariant,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarisRiwayat extends StatelessWidget {
  const _BarisRiwayat({
    required this.laporan,
    this.disorot = false,
    this.onTap,
  });

  final Report laporan;
  final bool disorot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool selesai = laporan.status == ReportStatus.selesai;
    final String judul = laporan.alamat?.trim().isNotEmpty == true
        ? laporan.alamat!
        : (laporan.keterangan.isEmpty
              ? 'Laporan ${nomorTiket(laporan.id)}'
              : laporan.keterangan);
    final String ringkasStatus = selesai
        ? 'Selesai · ${laporan.keterangan.isNotEmpty ? laporan.keterangan : "Penanganan tuntas"}'
        : 'Ditolak · ${laporan.keterangan.isNotEmpty ? laporan.keterangan : "Laporan tidak valid"}';
    final DateTime waktu = laporan.selesaiPada ?? laporan.dibuatPada;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 350),
      decoration: BoxDecoration(
        color: disorot ? SaberColors.primaryTint : Colors.transparent,
        borderRadius: BorderRadius.circular(SaberRadius.sm),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: SaberSpacing.md,
            horizontal: SaberSpacing.xs,
          ),
          child: Row(
          children: [
            ThumbnailLaporan(fotoUrl: laporan.fotoUrl),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          judul,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SaberTypography.titleMd.copyWith(
                            fontWeight: FontWeight.w600,
                            color: SaberColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: SaberSpacing.sm),
                      Text(
                        nomorTiket(laporan.id),
                        style: SaberTypography.monoMd.copyWith(
                          color: SaberColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ringkasStatus,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatTanggalJam(waktu),
                    style: SaberTypography.labelSm.copyWith(
                      color: selesai
                          ? SaberColors.primaryDark
                          : SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
