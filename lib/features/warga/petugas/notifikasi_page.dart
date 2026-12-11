import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Daftar notifikasi dalam aplikasi (T32).
///
/// Isinya berasal dari perubahan status laporan milik pengguna dan status
/// pengajuan sebagai petugas.
class NotifikasiPage extends StatelessWidget {
  const NotifikasiPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Notifikasi',
            subjudul: 'Pemberitahuan laporan dan pengajuan',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Notifikasi>>(
              future: repo.daftarNotifikasi('warga-1'),
              builder: (
                BuildContext context,
                AsyncSnapshot<List<Notifikasi>> snapshot,
              ) {
                final List<Notifikasi> daftar =
                    snapshot.data ?? const <Notifikasi>[];

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (daftar.isEmpty) {
                  return const SaberEmptyState(
                    judul: 'Belum ada notifikasi',
                    deskripsi:
                        'Perubahan status laporan dan hasil pengajuan petugas muncul di sini.',
                    ikon: Icons.notifications_none,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                  itemCount: daftar.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: SaberSpacing.md),
                  itemBuilder: (BuildContext context, int index) =>
                      _BarisNotifikasi(notifikasi: daftar[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu baris notifikasi.
class _BarisNotifikasi extends StatelessWidget {
  const _BarisNotifikasi({required this.notifikasi});

  final Notifikasi notifikasi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: SaberColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_active_outlined,
              size: 20,
              color: SaberColors.primaryDark,
            ),
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notifikasi.judul,
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.textPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xs),
                Text(
                  notifikasi.pesan,
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xs),
                Text(
                  formatTanggalJam(notifikasi.waktu),
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!notifikasi.dibaca)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: SaberColors.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
