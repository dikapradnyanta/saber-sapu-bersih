import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_avatar.dart';
import 'admin_buttons.dart';
import 'admin_card.dart';
import 'admin_chip.dart';
import 'admin_pengajuan_baris.dart';

/// Detail satu pengajuan petugas di panel admin.
class PengajuanDetail extends StatelessWidget {
  const PengajuanDetail({
    super.key,
    required this.pengajuan,
    required this.onRefresh,
  });

  final PetugasApplication? pengajuan;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final PetugasApplication? p = pengajuan;
    if (p == null) {
      return const AdminCard(child: Text('Pilih pengajuan untuk melihat detailnya.'));
    }
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AdminAvatar(nama: p.namaLengkap, radius: 26),
              const SizedBox(width: SaberSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.namaLengkap,
                      style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                    ),
                    Text(
                      '${p.instansi} · ${nomorPengajuan(p.id)}',
                      style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          PengajuanBaris(label: 'Nomor WhatsApp', nilai: p.noHp),
          PengajuanBaris(label: 'Nomor Identitas', nilai: p.noIdentitas),
          PengajuanBaris(label: 'Instansi', nilai: p.instansi),
          PengajuanBaris(label: 'Alasan', nilai: p.alasan),
          if (p.catatanAdmin != null)
            PengajuanBaris(label: 'Catatan Admin', nilai: p.catatanAdmin!),
          const SizedBox(height: SaberSpacing.md),
          Row(
            children: [
              const Icon(Icons.folder_open_outlined, size: 18, color: SaberColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p.dokumenUrl == null
                      ? 'Dokumen belum dilampirkan.'
                      : 'Dokumen pendaftar terlampir.',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          if (p.status == PengajuanStatus.menunggu) ...[
            Row(
              children: [
                Expanded(
                  child: AdminPrimaryButton(
                    label: 'Terima Pengajuan',
                    onPressed: () => _proses(context, PengajuanStatus.disetujui),
                  ),
                ),
                const SizedBox(width: SaberSpacing.sm),
                AdminOutlineButton(
                  label: 'Tolak',
                  warna: SaberColors.statusTerlambat,
                  onPressed: () => _proses(context, PengajuanStatus.ditolak),
                ),
              ],
            ),
          ] else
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
    );
  }

  Future<void> _proses(BuildContext context, PengajuanStatus status) async {
    final PetugasApplication p = pengajuan!;
    await SaberScope.of(context).prosesPengajuanPetugas(
      pengajuanId: p.id,
      status: status,
    );
    onRefresh();
  }
}
