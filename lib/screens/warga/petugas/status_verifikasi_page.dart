import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'widgets/blok_catatan.dart';
import 'widgets/header_status.dart';
import 'widgets/kartu_pengajuan.dart';
import 'widgets/tahap_verifikasi.dart';

/// Layar status pengajuan sebagai petugas (T32).
///
/// Selama pengajuan menunggu, akun tetap berperan warga. Notifikasi di dalam
/// aplikasi memberi tahu begitu admin memutuskan.
class StatusVerifikasiPage extends StatelessWidget {
  const StatusVerifikasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<PetugasApplication?>(
        future: repo.pengajuanPetugas(repo.idPengguna),
        builder: (
          BuildContext context,
          AsyncSnapshot<PetugasApplication?> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SaberLoading();
          }

          final PetugasApplication? pengajuan = snapshot.data;
          if (pengajuan == null) {
            return const SafeArea(
              child: SaberEmptyState(
                judul: 'Belum ada pengajuan',
                deskripsi: 'Pengajuan sebagai petugas akan tampil di sini.',
                ikon: Icons.assignment_turned_in_outlined,
              ),
            );
          }

          return SafeArea(
            child: Column(
              children: [
                HeaderStatus(back: () => Navigator.of(context).maybePop()),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      SaberSpacing.pageMargin,
                      SaberSpacing.xl,
                      SaberSpacing.pageMargin,
                      SaberSpacing.xl,
                    ),
                    children: [
                      Text(
                        _judul(pengajuan.status),
                        style: SaberTypography.headlineLg.copyWith(
                          color: SaberColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.sm),
                      Text(
                        _deskripsi(pengajuan.status),
                        style: SaberTypography.bodyMd.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.xl),
                      KartuPengajuan(pengajuan: pengajuan),
                      const SizedBox(height: SaberSpacing.xl),
                      Text(
                        'Tahap Verifikasi',
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: SaberColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      TahapVerifikasi(status: pengajuan.status),
                      if (pengajuan.catatanAdmin != null) ...[
                        const SizedBox(height: SaberSpacing.xl),
                        BlokCatatan(catatan: pengajuan.catatanAdmin!),
                      ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SaberSpacing.pageMargin,
                    SaberSpacing.sm,
                    SaberSpacing.pageMargin,
                    SaberSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      SaberPrimaryButton(
                        label: 'Lanjut ke Beranda Warga',
                        onPressed: () =>
                            Navigator.of(context).pushReplacementNamed('/warga'),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pushReplacementNamed(
                          '/aktivasi-petugas',
                        ),
                        child: const Text('Gunakan kode undangan'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static String _judul(PengajuanStatus status) => switch (status) {
        PengajuanStatus.menunggu => 'Pengajuan sedang diverifikasi',
        PengajuanStatus.disetujui => 'Pengajuan disetujui',
        PengajuanStatus.ditolak => 'Pengajuan ditolak',
      };

  static String _deskripsi(PengajuanStatus status) => switch (status) {
        PengajuanStatus.menunggu =>
          'Admin DLHK sedang memeriksa surat tugasmu. Kamu tetap bisa memakai '
              'SaBer sebagai Warga sambil menunggu.',
        PengajuanStatus.disetujui =>
          'Akses Petugas sudah aktif. Kamu bisa memverifikasi laporan dan '
              'mengubah statusnya dari panel petugas.',
        PengajuanStatus.ditolak =>
          'Pengajuan belum bisa diproses. Baca catatan admin lalu perbaiki data.',
      };
}

