import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Tombol "Lokasi Saya" di pojok kanan peta.
class TombolGps extends StatelessWidget {
  const TombolGps({super.key, required this.memuat, required this.onTap});

  final bool memuat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SaberColors.surface,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: memuat ? null : onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: memuat
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(
                  Icons.my_location,
                  color: SaberColors.primaryDark,
                ),
        ),
      ),
    );
  }
}
