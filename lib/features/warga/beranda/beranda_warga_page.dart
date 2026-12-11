import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';
import '../riwayat/detail_laporan_page.dart';
import '../widgets/report_row.dart';

/// Beranda warga: lokasi, kampanye, layanan cepat, dan laporan terdekat.
class BerandaWargaPage extends StatelessWidget {
  const BerandaWargaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<List<Report>>(
        future: repo.daftarLaporan(),
        builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
          final List<Report> laporan = snapshot.data ?? const <Report>[];
          return Column(
            children: [
              _HeaderLokasi(
                onNotifikasi: () => Navigator.of(context).pushNamed('/notifikasi'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    SaberSpacing.pageMargin,
                    SaberSpacing.xl,
                    SaberSpacing.pageMargin,
                    SaberSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _JudulSeksi(judul: 'Kampanye Bersih', aksi: 'Lihat semua'),
                      const SizedBox(height: SaberSpacing.md),
                      const _BannerKampanye(),
                      const SizedBox(height: SaberSpacing.xl),
                      const _JudulSeksi(judul: 'Layanan', aksi: 'Lihat semua'),
                      const SizedBox(height: SaberSpacing.md),
                      const Row(
                        children: [
                          Expanded(
                            child: _LayananTile(
                              assetPath: 'assets/img/saber_svc_report.svg',
                              label: 'Lapor',
                            ),
                          ),
                          SizedBox(width: SaberSpacing.md),
                          Expanded(
                            child: _LayananTile(
                              assetPath: 'assets/img/saber_svc_map.svg',
                              label: 'Peta Titik',
                            ),
                          ),
                          SizedBox(width: SaberSpacing.md),
                          Expanded(
                            child: _LayananTile(
                              assetPath: 'assets/img/saber_svc_points.svg',
                              label: 'Poin Saya',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SaberSpacing.xl),
                      const _JudulSeksi(judul: 'Laporan Terdekat', aksi: 'Lihat semua'),
                      const SizedBox(height: SaberSpacing.sm),
                      if (laporan.isEmpty)
                        const SaberEmptyState(
                          judul: 'Belum ada laporan',
                          deskripsi:
                              'Laporan yang kamu buat dan laporan di sekitarmu akan muncul di sini.',
                          ikon: Icons.report_gmailerrorred_outlined,
                        )
                      else
                        ...laporan.take(3).map(
                          (Report r) => SaberReportRow(
                            laporan: r,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => DetailLaporanPage(laporan: r),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Kepala beranda: lokasi aktif dan tombol notifikasi.
class _HeaderLokasi extends StatelessWidget {
  const _HeaderLokasi({required this.onNotifikasi});

  final VoidCallback onNotifikasi;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(child: SaberHeaderBackground()),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
              SaberSpacing.pageMargin,
              SaberSpacing.xl,
            ),
            child: Row(
              children: [
                const Icon(Icons.location_on, size: 20, color: SaberColors.onPrimary),
                const SizedBox(width: SaberSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Denpasar Selatan',
                            style: SaberTypography.titleMd.copyWith(
                              fontWeight: FontWeight.w600,
                              color: SaberColors.onPrimary,
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: SaberColors.onPrimary,
                          ),
                        ],
                      ),
                      Text(
                        'Jl. Tukad Yeh Aya No. 42',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                SaberHeaderIconButton(
                  ikon: Icons.notifications_none,
                  onPressed: onNotifikasi,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Judul seksi dengan aksi di kanan.
class _JudulSeksi extends StatelessWidget {
  const _JudulSeksi({required this.judul, required this.aksi});

  final String judul;
  final String aksi;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          judul,
          style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
        ),
        Text(
          aksi,
          style: SaberTypography.labelSm.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.primaryDark,
          ),
        ),
      ],
    );
  }
}

/// Banner kampanye di beranda.
class _BannerKampanye extends StatelessWidget {
  const _BannerKampanye();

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
      child: Row(
        children: [
          const SaberIllustrationView(SaberIllustration.lapor, width: 96),
          const SizedBox(width: SaberSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lapor Cepat, Kota Bersih',
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.primaryDark,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xs),
                Text(
                  'Raih +10 poin tiap laporan tuntas diangkut.',
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
                const SizedBox(height: SaberSpacing.sm),
                Row(
                  children: [
                    Text(
                      'Lapor sekarang',
                      style: SaberTypography.labelSm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: SaberColors.secondary,
                      ),
                    ),
                    const SizedBox(width: SaberSpacing.xs),
                    const Icon(Icons.arrow_forward, size: 16, color: SaberColors.secondary),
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

/// Kotak layanan cepat.
class _LayananTile extends StatelessWidget {
  const _LayananTile({required this.assetPath, required this.label});

  final String assetPath;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x0D1F2937), blurRadius: 14, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          SvgPicture.asset(
            assetPath,
            width: 48,
            height: 48,
            fit: BoxFit.contain,
          ),
          const SizedBox(height: SaberSpacing.sm),
          Text(
            label,
            style: SaberTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: SaberColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
