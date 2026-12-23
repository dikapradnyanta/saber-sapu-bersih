import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_buttons.dart';
import 'admin_card.dart';
import 'admin_chip.dart';
import 'admin_table.dart';

/// Tabel daftar kode undangan beserta aksi kelola.
class KodeUndanganDaftar extends StatelessWidget {
  const KodeUndanganDaftar({
    super.key,
    required this.kode,
    required this.aktif,
    required this.onRefresh,
  });

  final List<InviteCode> kode;
  final int aktif;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Daftar Kode Undangan',
                    style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                  ),
                ),
                Text(
                  '$aktif aktif',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.primary),
                ),
              ],
            ),
          ),
          const AdminTableHead(
            judul: ['Kode', 'Wilayah', 'Kuota', 'Kedaluwarsa', 'Status', 'Aksi'],
            flexKolom: [4, 3, 3, 4, 4],
          ),
          if (kode.isEmpty)
            const Padding(
              padding: EdgeInsets.all(SaberSpacing.xl),
              child: Text('Belum ada kode undangan.'),
            )
          else
            for (final InviteCode k in kode)
              AdminTableRow(
                sel: false,
                flexKolom: const [4, 3, 3, 4, 4],
                judul: Text(
                  k.kode,
                  style: SaberTypography.monoMd.copyWith(color: SaberColors.textPrimary),
                ),
                kolom: [
                  Text(
                    k.wilayah ?? '-',
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  Text(
                    '${k.terpakai}/${k.kuota}',
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  Text(
                    formatTanggalJam(k.kedaluwarsaPada),
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                  AdminChip(
                    label: _labelStatus(k),
                    warna: _warnaStatus(k),
                  ),
                  Wrap(
                    spacing: 4,
                    children: [
                      AdminOutlineButton(
                        label: 'Salin',
                        onPressed: () => _salin(context, k),
                      ),
                      if (k.status == KodeStatus.aktif)
                        AdminOutlineButton(
                          label: 'Cabut',
                          warna: SaberColors.statusTerlambat,
                          onPressed: () => _ubahStatus(context, k, KodeStatus.dicabut),
                        ),
                      if (k.status != KodeStatus.arsip &&
                          (k.status == KodeStatus.dicabut ||
                              k.sisaKuota == 0 ||
                              !k.kedaluwarsaPada.isAfter(DateTime.now())))
                        AdminOutlineButton(
                          label: 'Arsipkan',
                          onPressed: () => _ubahStatus(context, k, KodeStatus.arsip),
                        ),
                      AdminOutlineButton(
                        label: 'Hapus',
                        warna: SaberColors.statusTerlambat,
                        onPressed: () => _hapus(context, k),
                      ),
                    ],
                  ),
                ],
              ),
        ],
      ),
    );
  }

  static String _labelStatus(InviteCode k) {
    if (k.status == KodeStatus.dicabut) return 'Dicabut';
    if (k.status == KodeStatus.arsip) return 'Diarsipkan';
    if (!k.kedaluwarsaPada.isAfter(DateTime.now())) return 'Kedaluwarsa';
    if (k.sisaKuota == 0) return 'Penuh';
    return 'Aktif';
  }

  static Color _warnaStatus(InviteCode k) {
    if (k.status == KodeStatus.dicabut) return SaberColors.statusDitolak;
    if (k.status == KodeStatus.arsip) return SaberColors.textVariant;
    if (!k.kedaluwarsaPada.isAfter(DateTime.now())) return SaberColors.statusTerlambat;
    if (k.sisaKuota == 0) return SaberColors.statusDiangkut;
    return SaberColors.statusSelesai;
  }

  Future<void> _salin(BuildContext context, InviteCode k) async {
    await Clipboard.setData(ClipboardData(text: k.kode));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kode ${k.kode} disalin.')),
    );
  }

  Future<void> _ubahStatus(
    BuildContext context,
    InviteCode k,
    KodeStatus status,
  ) async {
    try {
      await SaberScope.of(context).setStatusKodeUndangan(kode: k.kode, status: status);
      onRefresh();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal memperbarui status kode undangan.')),
      );
    }
  }

  Future<void> _hapus(BuildContext context, InviteCode k) async {
    try {
      await SaberScope.of(context).hapusKodeUndangan(k.kode);
      onRefresh();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus kode undangan.')),
      );
    }
  }
}
