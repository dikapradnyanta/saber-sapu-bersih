import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris pilihan berupa dropdown di halaman pengaturan.
class PengaturanPilihan extends StatelessWidget {
  const PengaturanPilihan({
    super.key,
    required this.label,
    required this.nilai,
    required this.opsi,
    required this.onUbah,
  });

  final String label;
  final String nilai;
  final List<String> opsi;
  final ValueChanged<String> onUbah;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          value: nilai,
          isExpanded: true,
          items: opsi
              .map((String o) => DropdownMenuItem<String>(value: o, child: Text(o)))
              .toList(),
          onChanged: (String? v) {
            if (v != null) onUbah(v);
          },
        ),
      ],
    );
  }
}
