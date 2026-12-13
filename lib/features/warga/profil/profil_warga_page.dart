import 'package:flutter/material.dart';

import '../../../core/app_router.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Profil warga: identitas, poin, dan menu akun.
class ProfilWargaPage extends StatelessWidget {
  const ProfilWargaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          const SaberPageHeader(judul: 'Profil'),
          Expanded(
            child: FutureBuilder<Profile?>(
              future: repo.profil(repo.idPengguna),
              builder: (BuildContext context, AsyncSnapshot<Profile?> snapshot) {
                final Profile? profil = snapshot.data;
                return ListView(
                  padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                  children: [
                    _KartuProfil(profil: profil),
                    const SizedBox(height: SaberSpacing.xl),
                    const _MenuItem(
                      ikon: Icons.notifications_none,
                      judul: 'Notifikasi',
                      deskripsi: 'Kabar status laporan dan pengajuan petugas',
                    ),
                    const _MenuItem(
                      ikon: Icons.history,
                      judul: 'Riwayat Laporan',
                      deskripsi: 'Semua laporan yang pernah kamu kirim',
                    ),
                    const _MenuItem(
                      ikon: Icons.help_outline,
                      judul: 'Bantuan',
                      deskripsi: 'Cara melapor dan cara mendapat poin',
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    OutlinedButton(
                      onPressed: () async {
                        await repo.keluar();
                        if (!context.mounted) return;
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          SaberRoutes.login,
                          (Route<void> _) => false,
                        );
                      },
                      child: const Text('Keluar'),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu identitas warga.
class _KartuProfil extends StatelessWidget {
  const _KartuProfil({required this.profil});

  final Profile? profil;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.primaryTint),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: SaberColors.primary,
            child: Text(
              (profil?.nama ?? '?').isEmpty
                  ? '?'
                  : (profil!.nama).substring(0, 1).toUpperCase(),
              style: SaberTypography.titleLg.copyWith(color: SaberColors.onPrimary),
            ),
          ),
          const SizedBox(width: SaberSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profil?.nama ?? 'Warga Saber',
                  style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                ),
                const SizedBox(height: 2),
                Text(
                  userRoleLabels[profil?.role ?? UserRole.warga] ?? 'Warga',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
                const SizedBox(height: SaberSpacing.sm),
                Text(
                  '${profil?.poin ?? 0} poin',
                  style: SaberTypography.labelLg.copyWith(color: SaberColors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris menu profil.
class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.ikon,
    required this.judul,
    required this.deskripsi,
  });

  final IconData ikon;
  final String judul;
  final String deskripsi;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
      child: Row(
        children: [
          Icon(ikon, size: 22, color: SaberColors.primaryDark),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  judul,
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
                Text(
                  deskripsi,
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: SaberColors.textSecondary),
        ],
      ),
    );
  }
}
