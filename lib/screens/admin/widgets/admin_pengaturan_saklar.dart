import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Saklar dengan judul dan keterangan di halaman pengaturan.
class PengaturanSaklar extends StatelessWidget {
  const PengaturanSaklar({
    super.key,
    required this.judul,
    required this.deskripsi,
    required this.nilai,
    required this.onUbah,
  });

  final String judul;
  final String deskripsi;
  final bool nilai;
  final ValueChanged<bool> onUbah;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul, style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary)),
              Text(
                deskripsi,
                style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
              ),
            ],
          ),
        ),
        Switch(value: nilai, onChanged: onUbah),
      ],
    );
  }
}
