import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/screens/petugas/detail_laporan_petugas_page.dart';
import 'package:saber/screens/warga/widgets/report_row.dart';
import 'widgets/banner_kampanye.dart';
import 'widgets/header_lokasi.dart';
import 'widgets/layanan_tile.dart';

/// Beranda warga: lokasi, kampanye, layanan cepat, dan laporan terdekat.
class BerandaWargaPage extends StatelessWidget {
  const BerandaWargaPage({super.key, this.onBukaTab});

  /// Dipakai untuk membuka tab lain di navigasi bawah, contoh tab Profil.
  final void Function(int indeks)? onBukaTab;

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<List<Report>>(
        future: repo.daftarLaporan(),
        builder: (BuildContext context, AsyncSnapshot<List<Report>> snapshot) {
          final List<Report> laporan = snapshot.data ?? const <Report>[];
          return Column(
            children: [
              HeaderLokasi(
                onNotifikasi: () =>
                    Navigator.of(context).pushNamed(SaberRoutes.notifikasi),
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
                      SaberSectionTitle(
                        besar: true,
                        aksiWarna: SaberColors.primaryDark,
                        judul: 'Kampanye Bersih',
                        aksi: 'Lihat semua',
                        onAksi: () => Navigator.of(context)
                            .pushNamed(SaberRoutes.formLaporan),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      BannerKampanye(
                        onTap: () => Navigator.of(context)
                            .pushNamed(SaberRoutes.formLaporan),
                      ),
                      const SizedBox(height: SaberSpacing.xl),
                      SaberSectionTitle(
                        besar: true,
                        aksiWarna: SaberColors.primaryDark,
                        judul: 'Layanan',
                        aksi: 'Lihat semua',
                        onAksi: () =>
                            Navigator.of(context).pushNamed(SaberRoutes.peta),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: LayananTile(
                              assetPath: 'assets/img/saber_svc_report.svg',
                              label: 'Lapor',
                              onTap: () => Navigator.of(context)
                                  .pushNamed(SaberRoutes.formLaporan),
                            ),
                          ),
                          const SizedBox(width: SaberSpacing.md),
                          Expanded(
                            child: LayananTile(
                              assetPath: 'assets/img/saber_svc_map.svg',
                              label: 'Peta Titik',
                              onTap: () => Navigator.of(context)
                                  .pushNamed(SaberRoutes.peta),
                            ),
                          ),
                          const SizedBox(width: SaberSpacing.md),
                          Expanded(
                            child: LayananTile(
                              assetPath: 'assets/img/saber_svc_points.svg',
                              label: 'Poin Saya',
                              onTap: () => onBukaTab?.call(3),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: SaberSpacing.xl),
                      SaberSectionTitle(
                        besar: true,
                        aksiWarna: SaberColors.primaryDark,
                        judul: 'Laporan Terdekat',
                        aksi: 'Lihat semua',
                        onAksi: () => onBukaTab?.call(1),
                      ),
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
                                builder: (_) => DetailLaporanPetugasPage(
                                  laporan: r,
                                  peranPengguna:
                                      repo.penggunaSaatIni?.role ?? UserRole.warga,
                                ),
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

