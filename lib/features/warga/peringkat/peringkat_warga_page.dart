import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Papan peringkat warga berdasarkan poin (T26).
/// Menampilkan maksimal 50 teratas, dengan penonjolan 3 teratas
/// dan baris milik pengguna yang sedang login.
class PeringkatWargaPage extends StatelessWidget {
  const PeringkatWargaPage({
    super.key,
    this.currentUserId,
  });

  /// ID pengguna yang sedang login (untuk penonjolan baris sendiri).
  final String? currentUserId;

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          const SaberPageHeader(
            judul: 'Papan Peringkat',
            subjudul: 'Warga paling peduli kebersihan (Top 50)',
          ),
          Expanded(
            child: FutureBuilder<List<Profile>>(
              future: repo.daftarProfil(),
              builder: (BuildContext context, AsyncSnapshot<List<Profile>> snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return SaberEmptyState(
                    judul: 'Gagal memuat peringkat',
                    deskripsi: '${snapshot.error}',
                    ikon: Icons.error_outline,
                  );
                }

                final List<Profile> semuaProfil = [...?snapshot.data];

                // Urutkan berdasarkan poin tertinggi. Aturan seri: berdasarkan nama/id alfabetis stabil.
                semuaProfil.sort((Profile a, Profile b) {
                  final int cmp = b.poin.compareTo(a.poin);
                  if (cmp != 0) return cmp;
                  return a.nama.compareTo(b.nama);
                });

                // Batasi maksimal 50 teratas
                final List<Profile> profil = semuaProfil.take(50).toList();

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
                    final int peringkat = i + 1;
                    final bool isMe = currentUserId != null && p.id == currentUserId;
                    final bool isTopThree = peringkat <= 3;

                    Color? badgeColor;
                    if (peringkat == 1) {
                      badgeColor = const Color(0xFFFFD700); // Emas
                    } else if (peringkat == 2) {
                      badgeColor = const Color(0xFFC0C0C0); // Perak
                    } else if (peringkat == 3) {
                      badgeColor = const Color(0xFFCD7F32); // Perunggu
                    }

                    return Container(
                      decoration: BoxDecoration(
                        color: isMe
                            ? SaberColors.primary.withValues(alpha: 0.08)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(SaberRadius.md),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: SaberSpacing.md,
                        horizontal: SaberSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          // Nomor Peringkat / Medali
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: badgeColor ?? SaberColors.surfaceContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '$peringkat',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: isTopThree ? Colors.white : SaberColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: SaberSpacing.md),
                          Expanded(
                            child: Row(
                              children: [
                                Text(
                                  p.nama,
                                  style: SaberTypography.titleMd.copyWith(
                                    fontWeight: isMe ? FontWeight.w700 : FontWeight.w600,
                                    color: SaberColors.textPrimary,
                                  ),
                                ),
                                if (isMe) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: SaberColors.primary,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Text(
                                      'Anda',
                                      style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Text(
                            '${p.poin} poin',
                            style: SaberTypography.labelLg.copyWith(color: SaberColors.primary, fontWeight: FontWeight.bold),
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
