import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/status_style.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';
import '../riwayat/detail_laporan_page.dart';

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
              const _HeaderLokasi(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    SaberSpacing.pageMargin,
                    SaberSpacing.lg,
                    SaberSpacing.pageMargin,
                    SaberSpacing.xl,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _JudulSeksi(judul: 'Kampanye Bersih', aksi: 'Lihat semua'),
                      const SizedBox(height: SaberSpacing.md),
                      const _BannerKampanye(),
                      const SizedBox(height: SaberSpacing.xl),
                      _JudulSeksi(judul: 'Layanan', aksi: 'Lihat semua'),
                      const SizedBox(height: SaberSpacing.md),
                      const Row(
                        children: [
                          Expanded(child: _LayananTile(ikon: Icons.add_a_photo_outlined, label: 'Lapor')),
                          SizedBox(width: SaberSpacing.md),
                          Expanded(child: _LayananTile(ikon: Icons.map_outlined, label: 'Peta Titik')),
                          SizedBox(width: SaberSpacing.md),
                          Expanded(child: _LayananTile(ikon: Icons.stars_outlined, label: 'Poin Saya')),
                        ],
                      ),
                      const SizedBox(height: SaberSpacing.xl),
                      _JudulSeksi(judul: 'Laporan Terdekat', aksi: 'Lihat semua'),
                      const SizedBox(height: SaberSpacing.md),
                      if (laporan.isEmpty)
                        const SaberEmptyState(
                          judul: 'Belum ada laporan',
                          deskripsi: 'Laporan yang kamu buat dan laporan di sekitarmu akan muncul di sini.',
                          ikon: Icons.report_gmailerrorred_outlined,
                        )
                      else
                        ...laporan.take(3).map((Report r) => _BarisLaporan(laporan: r)),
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
  const _HeaderLokasi();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.lg,
        SaberSpacing.pageMargin,
        SaberSpacing.lg,
      ),
      child: Row(
        children: [
          const Icon(Icons.location_on, size: 22, color: SaberColors.onPrimary),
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
                    const Icon(Icons.keyboard_arrow_down, size: 18, color: SaberColors.onPrimary),
                  ],
                ),
                Text(
                  'Jl. Tukad Yeh Aya No. 42',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.onPrimary),
                ),
              ],
            ),
          ),
          const SaberHeaderIconButton(
            ikon: Icons.notifications_none,
            onPressed: _coba,
          ),
        ],
      ),
    );
  }

  static void _coba() {}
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
          const SizedBox(height: SaberSpacing.sm),
          Text(
            'Raih +10 poin tiap laporan tuntas diangkut.',
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
          const SizedBox(height: SaberSpacing.md),
          Row(
            children: [
              Text(
                'Lapor sekarang',
                style: SaberTypography.labelLg.copyWith(color: SaberColors.primary),
              ),
              const SizedBox(width: SaberSpacing.xs),
              const Icon(Icons.arrow_forward, size: 16, color: SaberColors.primary),
            ],
          ),
        ],
      ),
    );
  }
}

/// Kotak layanan cepat.
class _LayananTile extends StatelessWidget {
  const _LayananTile({required this.ikon, required this.label});

  final IconData ikon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
      ),
      child: Column(
        children: [
          Icon(ikon, size: 22, color: SaberColors.primaryDark),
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

/// Baris laporan di beranda dan daftar.
class _BarisLaporan extends StatelessWidget {
  const _BarisLaporan({required this.laporan});

  final Report laporan;

  @override
  Widget build(BuildContext context) {
    final Color warna = statusColor(laporan.status);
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
                    formatWaktuRelatif(laporan.dibuatPada),
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    statusHint(laporan.status),
                    style: SaberTypography.labelSm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: warna,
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
                color: SaberColors.primary,
                borderRadius: BorderRadius.circular(SaberRadius.sm),
              ),
              child: const Icon(Icons.near_me, size: 20, color: SaberColors.onPrimary),
            ),
          ],
        ),
      ),
    );
  }
}
