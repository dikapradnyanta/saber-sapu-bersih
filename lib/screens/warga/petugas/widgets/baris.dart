import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris label dan nilai di kartu pengajuan.
class Baris extends StatelessWidget {
  const Baris({
    super.key,
    required this.label,
    required this.nilai,
    this.mono = false,
  });

  final String label;
  final String nilai;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SaberSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: SaberTypography.labelSm.copyWith(
                color: SaberColors.textVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              nilai,
              style: (mono ? SaberTypography.monoMd : SaberTypography.bodyMd)
                  .copyWith(color: SaberColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
