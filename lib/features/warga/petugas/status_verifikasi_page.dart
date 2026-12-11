import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Layar status verifikasi pengajuan petugas (T32).
///
/// Selama pengajuan menunggu, akun tetap berperan warga. Notifikasi di dalam
/// aplikasi memberi tahu begitu admin memutuskan.
class StatusVerifikasiPage extends StatelessWidget {
  const StatusVerifikasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<PetugasApplication?>(
        future: repo.pengajuanPetugas('warga-1'),
        builder: (
          BuildContext context,
          AsyncSnapshot<PetugasApplication?> snapshot,
        ) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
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

          final _TampilanStatus tampilan = _TampilanStatus.dari(pengajuan.status);

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                    children: [
                      const SizedBox(height: SaberSpacing.xl),
                      const Center(
                        child: SaberIllustrationView(
                          SaberIllustration.status,
                          width: 200,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.xl),
                      Text(
                        tampilan.judul,
                        textAlign: TextAlign.center,
                        style: SaberTypography.headlineLg.copyWith(
                          color: SaberColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      Text(
                        tampilan.deskripsi,
                        textAlign: TextAlign.center,
                        style: SaberTypography.bodyMd.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.xl),
                      _KartuPengajuan(pengajuan: pengajuan),
                      if (pengajuan.catatanAdmin != null) ...[
                        const SizedBox(height: SaberSpacing.md),
                        _KartuCatatan(catatan: pengajuan.catatanAdmin!),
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
                        label: 'Kembali ke beranda',
                        onPressed: () =>
                            Navigator.of(context).pushReplacementNamed('/warga'),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      OutlinedButton(
                        onPressed: () =>
                            Navigator.of(context).pushReplacementNamed('/notifikasi'),
                        child: const Text('Lihat notifikasi'),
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
}

/// Tampilan sesuai status pengajuan.
class _TampilanStatus {
  const _TampilanStatus({
    required this.judul,
    required this.deskripsi,
    required this.warna,
  });

  final String judul;
  final String deskripsi;
  final Color warna;

  static _TampilanStatus dari(PengajuanStatus status) => switch (status) {
        PengajuanStatus.menunggu => _TampilanStatus(
            judul: 'Pengajuan sedang diverifikasi',
            deskripsi:
                'Admin sedang memeriksa data pengajuanmu. Kamu tetap berperan warga '
                'sampai keputusan dibuat.',
            warna: SaberColors.statusDilaporkan,
          ),
        PengajuanStatus.disetujui => _TampilanStatus(
            judul: 'Pengajuan disetujui',
            deskripsi:
                'Peran petugas aktif. Kamu bisa memverifikasi laporan dan mengubah '
                'statusnya dari panel petugas.',
            warna: SaberColors.statusSelesai,
          ),
        PengajuanStatus.ditolak => _TampilanStatus(
            judul: 'Pengajuan ditolak',
            deskripsi:
                'Pengajuan belum bisa disetujui. Baca catatan admin lalu perbaiki data.',
            warna: SaberColors.statusDitolak,
          ),
      };
}

/// Ringkasan isi pengajuan.
class _KartuPengajuan extends StatelessWidget {
  const _KartuPengajuan({required this.pengajuan});

  final PetugasApplication pengajuan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Data pengajuan',
                style: SaberTypography.titleMd.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SaberColors.textPrimary,
                ),
              ),
              SaberStatusBadge(
                label: pengajuanStatusLabels[pengajuan.status]!,
                color: _TampilanStatus.dari(pengajuan.status).warna,
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.md),
          _Baris(label: 'Nama', nilai: pengajuan.namaLengkap),
          _Baris(label: 'Instansi', nilai: pengajuan.instansi),
          _Baris(label: 'No. HP', nilai: pengajuan.noHp),
          _Baris(label: 'No. identitas', nilai: pengajuan.noIdentitas),
          _Baris(label: 'Alasan', nilai: pengajuan.alasan),
        ],
      ),
    );
  }
}

/// Baris label dan nilai di kartu pengajuan.
class _Baris extends StatelessWidget {
  const _Baris({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SaberSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: SaberTypography.labelSm.copyWith(
                color: SaberColors.textVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: SaberTypography.bodyMd.copyWith(
                color: SaberColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Catatan admin untuk pengajuan yang ditolak.
class _KartuCatatan extends StatelessWidget {
  const _KartuCatatan({required this.catatan});

  final String catatan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.primaryTint,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan admin',
            style: SaberTypography.titleMd.copyWith(
              fontWeight: FontWeight.w600,
              color: SaberColors.primaryDark,
            ),
          ),
          const SizedBox(height: SaberSpacing.sm),
          Text(
            catatan,
            style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          ),
        ],
      ),
    );
  }
}
