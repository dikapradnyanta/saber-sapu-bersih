import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_avatar.dart';
import 'admin_buttons.dart';
import 'admin_card.dart';

/// Kartu pengajuan petugas yang menunggu di dashboard admin.
class DashboardKartuPengajuan extends StatelessWidget {
  const DashboardKartuPengajuan({
    super.key,
    required this.pengajuan,
    required this.onRefresh,
  });

  final List<PetugasApplication> pengajuan;
  final VoidCallback onRefresh;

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
                  'Pengajuan Petugas',
                  style: SaberTypography.titleMd.copyWith(color: SaberColors.textPrimary),
                ),
              ),
              Text(
                '${pengajuan.length} menunggu',
                style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.md),
          if (pengajuan.isEmpty)
            Text(
              'Tidak ada pengajuan yang menunggu.',
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
            )
          else
            for (final PetugasApplication p in pengajuan.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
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
                            p.instansi,
                            style: SaberTypography.labelSm.copyWith(
                              color: SaberColors.textVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    AdminOutlineButton(
                      label: 'Terima',
                      onPressed: () => _proses(context, p, PengajuanStatus.disetujui),
                    ),
                    const SizedBox(width: 8),
                    AdminOutlineButton(
                      label: 'Tolak',
                      warna: SaberColors.statusTerlambat,
                      onPressed: () => _proses(context, p, PengajuanStatus.ditolak),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _proses(
    BuildContext context,
    PetugasApplication p,
    PengajuanStatus status,
  ) async {
    await SaberScope.of(context).prosesPengajuanPetugas(
      pengajuanId: p.id,
      status: status,
    );
    onRefresh();
  }
}
