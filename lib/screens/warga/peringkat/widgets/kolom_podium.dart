import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/screens/warga/peringkat/initials.dart';

/// Satu kolom panggung: avatar, lencana TOP, nama, dan poin.
class KolomPodium extends StatelessWidget {
  const KolomPodium({
    super.key,
    required this.profil,
    required this.poin,
    required this.peringkat,
  });

  final Profile? profil;
  final int poin;
  final int peringkat;

  static const Map<int, Color> _warnaLencana = <int, Color>{
    1: SaberColors.statusDiangkut,
    2: SaberColors.primaryTint,
    3: SaberColors.secondary,
  };

  @override
  Widget build(BuildContext context) {
    final Profile? p = profil;
    if (p == null) return const SizedBox.shrink();

    final Color lencana = _warnaLencana[peringkat]!;
    final bool kampiun = peringkat == 1;

    // Tinggi kolom panggung: juara paling tinggi, lalu runner, lalu ketiga.
    const Map<int, double> tinggiKolom = <int, double>{1: 128, 2: 104, 3: 88};

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: kampiun ? 64 : 56,
              height: kampiun ? 64 : 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: SaberColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: lencana,
                  width: kampiun ? 4 : 2,
                ),
              ),
              child: Text(
                initials(p.nama),
                style: (kampiun
                        ? SaberTypography.titleLg
                        : SaberTypography.titleMd)
                    .copyWith(
                  fontWeight: FontWeight.w600,
                  color: SaberColors.primaryDark,
                ),
              ),
            ),
            Positioned(
              bottom: -8,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SaberSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: lencana,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'TOP $peringkat',
                    style: SaberTypography.labelSm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: peringkat == 1
                          ? SaberColors.textPrimary
                          : (peringkat == 2
                              ? SaberColors.primaryDark
                              : SaberColors.onPrimary),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: SaberSpacing.lg),
        Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: tinggiKolom[peringkat] ?? 88),
          padding: const EdgeInsets.fromLTRB(
            SaberSpacing.xs,
            SaberSpacing.lg,
            SaberSpacing.xs,
            SaberSpacing.md,
          ),
          decoration: BoxDecoration(
            color: kampiun ? SaberColors.surface : SaberColors.primaryTint,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                p.nama,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: (kampiun
                        ? SaberTypography.labelLg
                        : SaberTypography.labelSm)
                    .copyWith(
                  fontWeight: FontWeight.w600,
                  color: SaberColors.primaryDark,
                ),
              ),
              const SizedBox(height: SaberSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: SaberSpacing.sm,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: SaberColors.primaryDark,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$poin poin',
                  style: SaberTypography.labelSm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
