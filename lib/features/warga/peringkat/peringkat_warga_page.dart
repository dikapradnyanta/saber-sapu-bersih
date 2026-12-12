import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Papan peringkat warga berdasarkan poin.
class PeringkatWargaPage extends StatelessWidget {
  const PeringkatWargaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          const SaberPageHeader(
            judul: 'Peringkat Warga',
            subjudul: 'Warga paling peduli kebersihan',
          ),
          Expanded(
            child: FutureBuilder<List<Profile>>(
              future: repo.daftarProfil(),
              builder: (BuildContext context, AsyncSnapshot<List<Profile>> snapshot) {
                final List<Profile> profil = [...?snapshot.data]
                  ..sort((Profile a, Profile b) => b.poin.compareTo(a.poin));

                if (profil.isEmpty) {
                  return const SaberEmptyState(
                    judul: 'Peringkat masih kosong',
                    deskripsi: 'Poin akan muncul di sini setelah laporan pertama selesai diangkut.',
                    ikon: Icons.leaderboard_outlined,
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                  itemCount: profil.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: SaberColors.border),
                  itemBuilder: (BuildContext context, int i) {
                    final Profile p = profil[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${i + 1}',
                              style: SaberTypography.titleMd.copyWith(
                                fontWeight: FontWeight.w700,
                                color: i == 0 ? SaberColors.primary : SaberColors.textVariant,
                              ),
                            ),
                          ),
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: SaberColors.primaryTint,
                            child: Text(
                              p.nama.isEmpty ? '?' : p.nama.substring(0, 1).toUpperCase(),
                              style: SaberTypography.titleMd.copyWith(
                                color: SaberColors.primaryDark,
                              ),
                            ),
                          ),
                          const SizedBox(width: SaberSpacing.md),
                          Expanded(
                            child: Text(
                              p.nama,
                              style: SaberTypography.titleMd.copyWith(
                                fontWeight: FontWeight.w600,
                                color: SaberColors.textPrimary,
                              ),
                            ),
                          ),
                          Text(
                            '${p.poin} poin',
                            style: SaberTypography.labelLg.copyWith(color: SaberColors.primary),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
