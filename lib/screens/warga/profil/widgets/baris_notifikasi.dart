import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris notifikasi dengan sakelar.
class BarisNotifikasi extends StatelessWidget {
  const BarisNotifikasi({super.key, required this.aktif, required this.onUbah});

  final bool aktif;
  final ValueChanged<bool> onUbah;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
      child: Row(
        children: [
          const Icon(Icons.notifications_active, size: 20, color: SaberColors.primaryDark),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Text(
              'Notifikasi Status Laporan',
              style: SaberTypography.bodyMd.copyWith(
                color: SaberColors.textPrimary,
              ),
            ),
          ),
          Switch(
            value: aktif,
            onChanged: onUbah,
            activeColor: SaberColors.onPrimary,
            activeTrackColor: SaberColors.primary,
          ),
        ],
      ),
    );
  }
}
