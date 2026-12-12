import 'package:flutter/material.dart';

import '../../core/formatters.dart';
import '../../core/status_style.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../../data/repository_scope.dart';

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
  SaberRepository? _repo;
  bool _sedangMemuat = true;
  String? _pesanError;
  List<Report> _laporan = const <Report>[];
  int _token = -1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final SaberRepository repo = SaberScope.of(context);
    if (_repo != repo || _token != widget.refreshToken) {
      _repo = repo;
      _token = widget.refreshToken;
      _muatLaporan();
    }
  }

  Future<void> _muatLaporan() async {
    final SaberRepository? repo = _repo;
    if (repo == null) return;

    setState(() {
      _sedangMemuat = true;
      _pesanError = null;
    });

    try {
      final List<Report> hasil = await repo.daftarLaporan();
      final List<Report> terurut = List<Report>.of(hasil)
        ..sort((Report a, Report b) => b.dibuatPada.compareTo(a.dibuatPada));

      if (!mounted) return;
      setState(() {
        _laporan = terurut;
        _sedangMemuat = false;
      });
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _pesanError = _petakanError(e);
        _sedangMemuat = false;
      });
    }
  }

  String _petakanError(Exception error) {
    final String pesan = error.toString();
    if (pesan.contains('42501') || pesan.toLowerCase().contains('permission')) {
      return 'Akun Anda belum memiliki akses petugas untuk melihat semua laporan.';
    }
    return 'Gagal memuat daftar laporan. Periksa koneksi internet lalu coba lagi.';
  }

  @override
  Widget build(BuildContext context) {
    final String subjudul = _sedangMemuat
        ? 'Memuat laporan...'
        : '${_laporan.length} laporan masuk';

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Daftar Laporan',
            subjudul: subjudul,
            trailing: SaberHeaderIconButton(
              ikon: Icons.refresh,
              onPressed: _sedangMemuat ? () {} : _muatLaporan,
            ),
          ),
          Expanded(child: _bangunIsi()),
        ],
      ),
    );
  }

  Widget _bangunIsi() {
    if (_sedangMemuat) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: SaberColors.primary),
            SizedBox(height: SaberSpacing.md),
            Text('Memuat daftar laporan...'),
          ],
        ),
      );
    }

    if (_pesanError != null) {
      return SaberEmptyState(
        judul: 'Tidak dapat memuat laporan',
        deskripsi: _pesanError!,
        ikon: Icons.error_outline,
        aksi: SizedBox(
          width: 200,
          child: SaberPrimaryButton(
            label: 'Coba Lagi',
            onPressed: _muatLaporan,
          ),
        ),
      );
    }

    if (_laporan.isEmpty) {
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
        itemCount: _laporan.length,
        separatorBuilder: (_, __) => const SizedBox(height: SaberSpacing.md),
        itemBuilder: (BuildContext context, int index) {
          final Report item = _laporan[index];
          return _KartuLaporanPetugas(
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

class _KartuLaporanPetugas extends StatelessWidget {
  const _KartuLaporanPetugas({
    required this.laporan,
    this.onTap,
  });

  final Report laporan;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final String judul = (laporan.alamat != null && laporan.alamat!.trim().isNotEmpty)
        ? laporan.alamat!.trim()
        : (laporan.keterangan.trim().isNotEmpty
            ? laporan.keterangan.trim()
            : 'Tanpa keterangan');
    final bool adaAlamatDanKeterangan =
        laporan.alamat != null &&
        laporan.alamat!.trim().isNotEmpty &&
        laporan.keterangan.trim().isNotEmpty;

    return Material(
      color: SaberColors.surface,
      borderRadius: BorderRadius.circular(SaberRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        child: Container(
          padding: const EdgeInsets.all(SaberSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SaberRadius.md),
            border: Border.all(color: SaberColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ThumbnailLaporan(fotoUrl: laporan.fotoUrl),
              const SizedBox(width: SaberSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SaberStatusBadge(
                          label: statusLabel(laporan.status),
                          color: statusColor(laporan.status),
                        ),
                        const Spacer(),
                        Text(
                          nomorTiket(laporan.id),
                          style: SaberTypography.monoMd.copyWith(
                            fontSize: 12,
                            color: SaberColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Text(
                      judul,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    if (adaAlamatDanKeterangan) ...[
                      const SizedBox(height: 2),
                      Text(
                        laporan.keterangan.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: SaberTypography.bodyMd.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: SaberSpacing.xs),
                    Text(
                      '${formatTanggalJam(laporan.dibuatPada)} · ${formatWaktuRelatif(laporan.dibuatPada)}',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SaberSpacing.xs),
              const Padding(
                padding: EdgeInsets.only(top: SaberSpacing.lg),
                child: Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: SaberColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThumbnailLaporan extends StatelessWidget {
  const _ThumbnailLaporan({required this.fotoUrl});

  final String? fotoUrl;

  @override
  Widget build(BuildContext context) {
    final String? url = fotoUrl?.trim();
    if (url == null || url.isEmpty) {
      return const SaberPhotoPlaceholder(size: 64);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(SaberRadius.sm),
      child: Image.network(
        url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SaberPhotoPlaceholder(size: 64),
      ),
    );
  }
}
