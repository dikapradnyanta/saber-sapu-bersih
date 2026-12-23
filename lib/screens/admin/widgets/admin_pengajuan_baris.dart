import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris label dan nilai di detail pengajuan petugas.
class PengajuanBaris extends StatelessWidget {
  const PengajuanBaris({
    super.key,
    required this.label,
    required this.nilai,
  });

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
