import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/screens/warga/peringkat/initials.dart';

/// Satu baris peringkat di lembar putih.
class BarisPeringkat extends StatelessWidget {
  const BarisPeringkat({
    super.key,
    required this.peringkat,
    required this.profil,
    required this.poin,
    required this.saya,
  });

  final int peringkat;
  final Profile profil;
  final int poin;
  final bool saya;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$peringkat',
              textAlign: TextAlign.center,
              style: SaberTypography.labelLg.copyWith(
                color: saya ? SaberColors.primaryDark : SaberColors.textVariant,
              ),
            ),
          ),
          const SizedBox(width: SaberSpacing.md),
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: saya ? SaberColors.primaryTint : SaberColors.surfaceContainer,
              shape: BoxShape.circle,
              border: Border.all(
                color: saya ? SaberColors.primaryTint : SaberColors.border,
              ),
            ),
            child: Text(
              initials(profil.nama),
              style: SaberTypography.labelLg.copyWith(
                color: saya ? SaberColors.primaryDark : SaberColors.textVariant,
              ),
            ),
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  saya ? '${profil.nama} (Kamu)' : profil.nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SaberTypography.bodyMd.copyWith(
                    fontWeight:
                        saya ? FontWeight.w600 : FontWeight.w500,
                    color: saya
                        ? SaberColors.primaryDark
                        : SaberColors.textPrimary,
                  ),
                ),
                Text(
                  '${poin ~/ 10} laporan tuntas',
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$poin poin',
            style: SaberTypography.labelLg.copyWith(
              color: saya ? SaberColors.primaryDark : SaberColors.textVariant,
              fontWeight: saya ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
