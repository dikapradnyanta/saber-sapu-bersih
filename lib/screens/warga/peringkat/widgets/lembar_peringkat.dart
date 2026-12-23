import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'baris_peringkat.dart';

/// Lembar putih di bawah panggung: peringkat sisanya dan posisi sendiri.
class LembarPeringkat extends StatelessWidget {
  const LembarPeringkat({
    super.key,
    required this.profil,
    required this.idSaya,
    required this.poin,
  });

  /// Semua profil, sudah terurut dari poin tertinggi.
  final List<Profile> profil;
  final String? idSaya;
  final int Function(Profile) poin;

  @override
  Widget build(BuildContext context) {
    final List<Profile> sisanya = profil.skip(3).toList();

    final int indexSaya = idSaya == null
        ? -1
        : profil.indexWhere((Profile p) => p.id == idSaya);
    final Profile? saya = indexSaya < 0 ? null : profil[indexSaya];
    final int poinSaya = saya == null ? 0 : poin(saya);
    final int poinTigaBesar =
        profil.length >= 3 ? poin(profil[2]) : 0;
    final int kurang = poinTigaBesar - poinSaya;

    return Container(
      decoration: const BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.xl,
        SaberSpacing.pageMargin,
        SaberSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Peringkat Lainnya',
                style: SaberTypography.titleMd.copyWith(
                  fontWeight: FontWeight.w600,
                  color: SaberColors.textPrimary,
                ),
              ),
              Text(
                '+10 poin / tuntas',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.sm),
          Expanded(
            child: ListView.separated(
              itemCount: sisanya.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: SaberColors.border),
              itemBuilder: (BuildContext context, int i) {
                final Profile p = sisanya[i];
                return BarisPeringkat(
                  peringkat: 4 + i,
                  profil: p,
                  poin: poin(p),
                  saya: p.id == idSaya,
                );
              },
            ),
          ),
          if (saya != null) ...[
            const SizedBox(height: SaberSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: SaberSpacing.md,
                vertical: SaberSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: SaberColors.primaryTint,
                borderRadius: BorderRadius.circular(SaberRadius.md),
                border: Border.all(
                  color: SaberColors.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    '#${indexSaya + 1}',
                    style: SaberTypography.labelLg.copyWith(
                      color: SaberColors.primaryDark,
                    ),
                  ),
                  const SizedBox(width: SaberSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Posisi Kamu',
                          style: SaberTypography.bodyMd.copyWith(
                            fontWeight: FontWeight.w600,
                            color: SaberColors.primaryDark,
                          ),
                        ),
                        Text(
                          indexSaya < 3
                              ? 'Kamu sudah masuk 3 besar'
                              : '$kurang poin lagi ke 3 besar',
                          style: SaberTypography.labelSm.copyWith(
                            color: SaberColors.textVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$poinSaya poin',
                    style: SaberTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SaberColors.primaryDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
