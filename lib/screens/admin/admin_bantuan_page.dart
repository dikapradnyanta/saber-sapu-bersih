import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'admin_widgets.dart';

/// Halaman bantuan operator: cara pakai panel admin.
class AdminBantuanPage extends StatelessWidget {
  const AdminBantuanPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AdminPageHeader(
          judul: 'Bantuan',
          deskripsi: 'Panduan singkat memakai panel admin SaBer.',
        ),
        const SizedBox(height: SaberSpacing.xl),
        AdminCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (String judul, String isi) in _panduan) ...[
                Text(
                  judul,
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  isi,
                  style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
                ),
                const SizedBox(height: SaberSpacing.lg),
              ],
            ],
          ),
        ),
      ],
    );
  }

  static const List<(String, String)> _panduan = [
    (
      'Meninjau laporan',
      'Buka Laporan Masuk, pilih satu baris, lalu lihat detail foto dan '
          'keterangannya di panel kanan.',
    ),
    (
      'Menugaskan petugas',
      'Pilih petugas pada dropdown "Tugaskan Petugas Terdekat", lalu tekan '
          'Kirim Penugasan. Status laporan berubah jadi Diverifikasi.',
    ),
    (
      'Memproses pengajuan petugas',
      'Buka Pengajuan Petugas, periksa berkas pendaftar, lalu tekan Terima '
          'Pengajuan atau Tolak.',
    ),
    (
      'Menerbitkan kode undangan',
      'Buka Kode Undangan, pilih Wilayah Penugasan, Kuota, dan Masa Berlaku, '
          ' lalu tekan Terbitkan Kode.',
    ),
    (
      'Menangani eskalasi',
      'Laporan yang lewat 48 jam ditandai merah di Dashboard dan bisa dibuka '
          'lewat Peta Eskalasi.',
    ),
  ];
}
