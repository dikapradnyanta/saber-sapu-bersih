import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'admin_avatar.dart';
import 'admin_card.dart';
import 'admin_chip.dart';

/// Daftar pengajuan petugas di panel admin.
class PengajuanDaftar extends StatelessWidget {
  const PengajuanDaftar({
    super.key,
    required this.pengajuan,
    required this.terpilih,
    required this.onPilih,
  });

  final List<PetugasApplication> pengajuan;
  final String? terpilih;
  final ValueChanged<String> onPilih;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          if (pengajuan.isEmpty)
            const Padding(
              padding: EdgeInsets.all(SaberSpacing.xl),
              child: Text('Tidak ada pengajuan pada tab ini.'),
            )
          else
            for (final PetugasApplication p in pengajuan)
              InkWell(
                onTap: () => onPilih(p.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: p.id == terpilih
                        ? SaberColors.primaryTint.withValues(alpha: 0.55)
                        : null,
                    border: const Border(
                      bottom: BorderSide(color: SaberColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      AdminAvatar(nama: p.namaLengkap),
                      const SizedBox(width: SaberSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.namaLengkap,
                              style: SaberTypography.titleMd.copyWith(
                                color: SaberColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${p.instansi} · ${formatWaktuRelatif(p.dibuatPada)}',
                              style: SaberTypography.labelSm.copyWith(
                                color: SaberColors.textVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      AdminChip(
                        label: pengajuanStatusLabels[p.status]!,
                        warna: switch (p.status) {
                          PengajuanStatus.menunggu => SaberColors.statusDiangkut,
                          PengajuanStatus.disetujui => SaberColors.statusSelesai,
                          PengajuanStatus.ditolak => SaberColors.statusDitolak,
                        },
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
