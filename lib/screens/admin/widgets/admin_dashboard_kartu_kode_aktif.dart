import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'admin_card.dart';

/// Kartu daftar kode undangan aktif di dashboard admin.
class DashboardKartuKodeAktif extends StatelessWidget {
  const DashboardKartuKodeAktif({super.key, required this.kode});

  final List<InviteCode> kode;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Kode Aktif',
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              Text(
                '${kode.length} aktif',
                style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.md),
          if (kode.isEmpty)
            Text(
              'Belum ada kode undangan yang aktif.',
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            )
          else
            for (final InviteCode k in kode.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            k.kode,
                            style: SaberTypography.monoMd.copyWith(
                              color: SaberColors.textPrimary,
                            ),
                          ),
                          Text(
                            k.wilayah ?? 'Tanpa wilayah',
                            style: SaberTypography.labelSm.copyWith(
                              color: SaberColors.textVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${k.terpakai}/${k.kuota}',
                      style: SaberTypography.labelLg.copyWith(
                        color: SaberColors.primaryDark,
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
