import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'baris.dart';

/// Ringkasan isi pengajuan.
class KartuPengajuan extends StatelessWidget {
  const KartuPengajuan({super.key, required this.pengajuan});

  final PetugasApplication pengajuan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
      ),
      child: Column(
        children: [
          Baris(
            label: 'Nomor Pengajuan',
            nilai: nomorPengajuan(pengajuan.id),
            mono: true,
          ),
          Baris(label: 'Pemohon', nilai: pengajuan.namaLengkap),
          Baris(label: 'Instansi', nilai: pengajuan.instansi),
          Baris(
            label: 'Dikirim pada',
            nilai: formatTanggalJam(pengajuan.dibuatPada),
          ),
          Baris(
            label: 'Lampiran',
            nilai: pengajuan.dokumenUrl ?? 'Belum ada lampiran',
          ),
        ],
      ),
    );
  }
}
