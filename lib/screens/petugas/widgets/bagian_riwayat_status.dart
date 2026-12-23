import 'package:flutter/material.dart';

import 'package:saber/core/formatters.dart';
import 'package:saber/core/status_style.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'info_kartu.dart';

/// Riwayat perubahan status laporan di detail petugas.
class BagianRiwayatStatus extends StatelessWidget {
  const BagianRiwayatStatus({
    super.key,
    required this.sedangMemuat,
    required this.errorInfo,
    required this.riwayat,
    required this.onCobaLagi,
  });

  final bool sedangMemuat;
  final String? errorInfo;
  final List<ReportStatusLog> riwayat;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return InfoKartu(
      children: [
        Text(
          'Riwayat Perubahan Status',
          style: SaberTypography.titleMd.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.textPrimary,
          ),
        ),
        const SizedBox(height: SaberSpacing.sm),
        if (sedangMemuat)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: SaberSpacing.sm),
            child: LinearProgressIndicator(color: SaberColors.primary),
          )
        else if (errorInfo != null)
          Row(
            children: [
              Expanded(
                child: Text(
                  errorInfo!,
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
              ),
              TextButton(
                onPressed: onCobaLagi,
                child: const Text('Coba Lagi'),
              ),
            ],
          )
        else if (riwayat.isEmpty)
          Text(
            'Belum ada perubahan status.',
            style: SaberTypography.labelSm.copyWith(
              color: SaberColors.textSecondary,
            ),
          )
        else
          ...riwayat.map(
            (ReportStatusLog log) => Padding(
              padding: const EdgeInsets.only(top: SaberSpacing.xs),
              child: Text(
                '${statusLabel(log.dariStatus)} → ${statusLabel(log.keStatus)} · ${formatTanggalJam(log.waktu)}',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
