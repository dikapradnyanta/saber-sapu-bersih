import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Kartu foto laporan di halaman detail petugas.
class FotoLaporanCard extends StatelessWidget {
  const FotoLaporanCard({super.key, required this.fotoUrl});

  final String? fotoUrl;

  @override
  Widget build(BuildContext context) {
    final String? url = fotoUrl?.trim();
    if (url == null || url.isEmpty) {
      return Container(
        height: 200,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: SaberColors.primaryTint,
          borderRadius: BorderRadius.circular(SaberRadius.md),
          border: Border.all(color: SaberColors.border),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SaberPhotoPlaceholder(size: 72),
            SizedBox(height: SaberSpacing.sm),
            Text('Foto belum tersedia'),
          ],
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(SaberRadius.md),
      child: SizedBox(
        height: 220,
        width: double.infinity,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (
            BuildContext context,
            Widget child,
            ImageChunkEvent? progress,
          ) {
            if (progress == null) return child;
            return Container(
              color: SaberColors.primaryTint,
              alignment: Alignment.center,
              child: const CircularProgressIndicator(color: SaberColors.primary),
            );
          },
          errorBuilder: (_, __, ___) => Container(
            color: SaberColors.primaryTint,
            alignment: Alignment.center,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  size: 40,
                  color: SaberColors.textSecondary,
                ),
                SizedBox(height: SaberSpacing.xs),
                Text('Foto gagal dimuat'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
