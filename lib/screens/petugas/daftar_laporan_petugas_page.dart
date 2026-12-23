import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/state/saber_state.dart';
import 'widgets/daftar_kartu_laporan_petugas.dart';

/// Halaman daftar seluruh laporan untuk panel petugas (T19).
///
/// Menampilkan semua laporan dari seluruh warga (terurut dari terbaru),
/// lengkap dengan loading, empty, error state, dan pull-to-refresh.
class DaftarLaporanPetugasPage extends StatefulWidget {
  const DaftarLaporanPetugasPage({
    super.key,
    this.onTapLaporan,
    this.refreshToken = 0,
  });

  /// Callback saat kartu laporan ditekan (akan dihubungkan ke layar detail T20).
  final ValueChanged<Report>? onTapLaporan;

  /// Dinaikkan saat status laporan berubah, supaya daftar dimuat ulang.
  final int refreshToken;

  @override
  State<DaftarLaporanPetugasPage> createState() =>
      _DaftarLaporanPetugasPageState();
}

class _DaftarLaporanPetugasPageState extends State<DaftarLaporanPetugasPage> {
  int _token = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_token != widget.refreshToken) {
      _token = widget.refreshToken;
      context.read<SaberState>().muatLaporan();
    }
  }

  Future<void> _muatLaporan() async {
    await context.read<SaberState>().muatLaporan();
  }

  @override
  Widget build(BuildContext context) {
    final SaberState state = context.watch<SaberState>();
    final String subjudul = state.sedangMemuat
        ? 'Memuat laporan...'
        : '${state.laporan.length} laporan masuk';

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Daftar Laporan',
            subjudul: subjudul,
            trailing: SaberHeaderIconButton(
              ikon: Icons.refresh,
              onPressed: state.sedangMemuat ? () {} : _muatLaporan,
            ),
          ),
          Expanded(child: _bangunIsi(state)),
        ],
      ),
    );
  }

  Widget _bangunIsi(SaberState state) {
    if (state.sedangMemuat) {
      return const SaberLoading(pesan: 'Memuat daftar laporan...');
    }

    if (state.pesanError != null) {
      return SaberErrorState(
        judul: 'Tidak dapat memuat laporan',
        pesan: state.pesanError!,
        onCobaLagi: _muatLaporan,
      );
    }

    if (state.laporan.isEmpty) {
      return RefreshIndicator(
        onRefresh: _muatLaporan,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 64),
            SaberEmptyState(
              judul: 'Belum ada laporan masuk',
              deskripsi:
                  'Semua laporan sampah liar dari warga akan muncul di sini.',
              aksi: SizedBox(
                width: 180,
                child: OutlinedButton(
                  onPressed: _muatLaporan,
                  child: const Text('Muat Ulang'),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _muatLaporan,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          SaberSpacing.pageMargin,
          SaberSpacing.lg,
          SaberSpacing.pageMargin,
          SaberSpacing.xl,
        ),
        itemCount: state.laporan.length,
        separatorBuilder: (_, __) => const SizedBox(height: SaberSpacing.md),
        itemBuilder: (BuildContext context, int index) {
          final Report item = state.laporan[index];
          return KartuLaporanPetugas(
            laporan: item,
            onTap: widget.onTapLaporan == null
                ? null
                : () => widget.onTapLaporan!(item),
          );
        },
      ),
    );
  }
}
