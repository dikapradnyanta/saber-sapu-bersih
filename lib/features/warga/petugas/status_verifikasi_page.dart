import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Layar status pengajuan sebagai petugas (T32).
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
        future: repo.pengajuanPetugas(repo.idPengguna),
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

          return SafeArea(
            child: Column(
              children: [
                _HeaderStatus(back: () => Navigator.of(context).maybePop()),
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
                      _KartuPengajuan(pengajuan: pengajuan),
                      const SizedBox(height: SaberSpacing.xl),
                      Text(
                        'Tahap Verifikasi',
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: SaberColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: SaberSpacing.md),
                      _TahapVerifikasi(status: pengajuan.status),
                      if (pengajuan.catatanAdmin != null) ...[
                        const SizedBox(height: SaberSpacing.xl),
                        _BlokCatatan(catatan: pengajuan.catatanAdmin!),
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
              'Saber sebagai Warga sambil menunggu.',
        PengajuanStatus.disetujui =>
          'Akses Petugas sudah aktif. Kamu bisa memverifikasi laporan dan '
              'mengubah statusnya dari panel petugas.',
        PengajuanStatus.ditolak =>
          'Pengajuan belum bisa diproses. Baca catatan admin lalu perbaiki data.',
      };
}

/// Kepala halaman status pengajuan.
class _HeaderStatus extends StatelessWidget {
  const _HeaderStatus({required this.back});

  final VoidCallback back;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: SaberColors.primaryDark,
      child: Stack(
        children: [
          const Positioned.fill(child: SaberHeaderBackground(scrim: 0.55)),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SaberWaveEdge(
              color: SaberColors.surface,
              wave: SaberWave.tipis,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
              SaberSpacing.pageMargin,
              SaberSpacing.xxl,
            ),
            child: Row(
              children: [
                Material(
                  color: SaberColors.surface.withValues(alpha: 0.9),
                  shape: const CircleBorder(),
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: back,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.chevron_left,
                        size: 20,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: SaberSpacing.md),
                Text(
                  'Status Pengajuan',
                  style: SaberTypography.titleLg.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.onPrimary,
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
        children: [
          _Baris(
            label: 'Nomor Pengajuan',
            nilai: nomorPengajuan(pengajuan.id),
            mono: true,
          ),
          _Baris(label: 'Pemohon', nilai: pengajuan.namaLengkap),
          _Baris(label: 'Instansi', nilai: pengajuan.instansi),
          _Baris(
            label: 'Dikirim pada',
            nilai: formatTanggalJam(pengajuan.dibuatPada),
          ),
          _Baris(
            label: 'Lampiran',
            nilai: pengajuan.dokumenUrl ?? 'Belum ada lampiran',
          ),
        ],
      ),
    );
  }
}

/// Baris label dan nilai di kartu pengajuan.
class _Baris extends StatelessWidget {
  const _Baris({required this.label, required this.nilai, this.mono = false});

  final String label;
  final String nilai;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SaberSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
              style: (mono ? SaberTypography.monoMd : SaberTypography.bodyMd)
                  .copyWith(color: SaberColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiga tahap verifikasi dengan tanda sudah, sedang, atau belum.
class _TahapVerifikasi extends StatelessWidget {
  const _TahapVerifikasi({required this.status});

  final PengajuanStatus status;

  @override
  Widget build(BuildContext context) {
    final List<String> tahap = const [
      'Berkas & identitas diterima',
      'Pemeriksaan oleh Admin DLHK',
      'Akses Petugas diaktifkan',
    ];

    // Tahap yang sudah selesai, tahap yang sedang berjalan, dan sisanya.
    final int selesai = switch (status) {
      PengajuanStatus.menunggu => 1,
      PengajuanStatus.disetujui => 3,
      PengajuanStatus.ditolak => 1,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(tahap.length, (int i) {
        final bool sudah = i < selesai;
        final bool sedang = i == selesai && selesai < tahap.length;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: sudah
                        ? SaberColors.primary
                        : sedang
                            ? SaberColors.primaryTint
                            : SaberColors.surfaceContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: sudah
                          ? SaberColors.primary
                          : sedang
                              ? SaberColors.primary
                              : SaberColors.border,
                    ),
                  ),
                  child: Icon(
                    sudah ? Icons.check : Icons.more_horiz,
                    size: 14,
                    color: sudah
                        ? SaberColors.onPrimary
                        : sedang
                            ? SaberColors.primaryDark
                            : SaberColors.textSecondary,
                  ),
                ),
                if (i < tahap.length - 1)
                  Container(
                    width: 2,
                    height: 22,
                    color: sudah ? SaberColors.primary : SaberColors.border,
                  ),
              ],
            ),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  tahap[i],
                  style: SaberTypography.bodyMd.copyWith(
                    fontWeight: sedang ? FontWeight.w600 : FontWeight.w400,
                    color: sudah
                        ? SaberColors.textPrimary
                        : sedang
                            ? SaberColors.primaryDark
                            : SaberColors.textVariant,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Catatan admin untuk pengajuan yang ditolak.
class _BlokCatatan extends StatelessWidget {
  const _BlokCatatan({required this.catatan});

  final String catatan;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.primaryTint,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Catatan Admin DLHK',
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
