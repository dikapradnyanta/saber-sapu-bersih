import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';

/// Layar berhasil setelah laporan dikirim.
class LaporanTerkirimPage extends StatelessWidget {
  const LaporanTerkirimPage({super.key, required this.nomorTiket});

  /// Nomor tiket laporan yang baru dibuat.
  final String nomorTiket;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const _HeroTerkirim(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                ),
                child: Column(
                  children: [
                    _KartuStruk(nomorTiket: nomorTiket),
                    const SizedBox(height: SaberSpacing.xl),
                    const _ProsesSelanjutnya(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SaberSpacing.pageMargin,
                0,
                SaberSpacing.pageMargin,
                SaberSpacing.xxl,
              ),
              child: Column(
                children: [
                  SaberPrimaryButton(
                    label: 'Pantau Status Laporan',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: SaberSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                        '/warga',
                        (Route<dynamic> _) => false,
                      ),
                      child: const Text('Kembali ke Beranda'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kepala halaman sukses dengan latar hijau.
class _HeroTerkirim extends StatelessWidget {
  const _HeroTerkirim();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(child: SaberHeaderBackground()),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SaberWaveEdge(
              color: SaberColors.surface,
              wave: SaberWave.rendah,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: SaberColors.surface,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0x291F2937),
                        blurRadius: 24,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    size: 32,
                    color: SaberColors.primaryDark,
                  ),
                ),
                const SizedBox(height: SaberSpacing.md),
                Text(
                  'Laporan Berhasil Terkirim',
                  textAlign: TextAlign.center,
                  style: SaberTypography.headlineLg.copyWith(
                    color: SaberColors.onPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.sm),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 290),
                  child: Text(
                    'Terima kasih! Petugas lapangan terdekat akan segera menindaklanjuti titik ini.',
                    textAlign: TextAlign.center,
                    style: SaberTypography.bodyMd.copyWith(
                      color: SaberColors.onPrimary,
                    ),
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

/// Kartu struk laporan yang baru dibuat.
class _KartuStruk extends StatelessWidget {
  const _KartuStruk({required this.nomorTiket});

  final String nomorTiket;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x141F2937), blurRadius: 24, offset: Offset(0, 8)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: SaberSpacing.lg,
              vertical: SaberSpacing.md,
            ),
            decoration: const BoxDecoration(
              color: SaberColors.surfaceContainer,
              border: Border(bottom: BorderSide(color: SaberColors.border)),
              borderRadius: BorderRadius.vertical(top: Radius.circular(SaberRadius.lg)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.receipt_long,
                      size: 18,
                      color: SaberColors.primaryDark,
                    ),
                    const SizedBox(width: SaberSpacing.sm),
                    Text(
                      'Nomor Tiket',
                      style: SaberTypography.titleMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Text(
                  nomorTiket,
                  style: SaberTypography.monoMd.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(SaberSpacing.lg),
            child: Column(
              children: const [
                _BarisStruk(judul: 'Lokasi', nilai: 'Jl. Tukad Yeh Aya No. 42'),
                _BarisStruk(judul: 'Jenis Sampah', nilai: 'Rumah Tangga'),
                _BarisStruk(judul: 'Estimasi Poin', nilai: '+10 poin saat tuntas'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris label dan nilai pada kartu struk.
class _BarisStruk extends StatelessWidget {
  const _BarisStruk({required this.judul, required this.nilai});

  final String judul;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.sm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            judul,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(width: SaberSpacing.md),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: SaberTypography.bodyMd.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Ringkasan proses selanjutnya.
class _ProsesSelanjutnya extends StatelessWidget {
  const _ProsesSelanjutnya();

  @override
  Widget build(BuildContext context) {
    const List<(String, IconData)> langkah = [
      ('Laporan tercatat di sistem', Icons.check),
      ('Verifikasi foto & titik oleh petugas', Icons.verified_outlined),
      ('Pembersihan tuntas & poin masuk', Icons.stars_outlined),
    ];

    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.primaryTint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Proses Selanjutnya',
            style: SaberTypography.titleMd.copyWith(
              fontWeight: FontWeight.w600,
              color: SaberColors.primaryDark,
            ),
          ),
          const SizedBox(height: SaberSpacing.md),
          ...langkah.map(
            ((String, IconData) item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xs),
              child: Row(
                children: [
                  Icon(item.$2, size: 18, color: SaberColors.primaryDark),
                  const SizedBox(width: SaberSpacing.md),
                  Expanded(
                    child: Text(
                      item.$1,
                      style: SaberTypography.bodyMd.copyWith(
                        color: SaberColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
