import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Thumbnail foto laporan di daftar laporan petugas.
class ThumbnailLaporan extends StatelessWidget {
  const ThumbnailLaporan({super.key, required this.fotoUrl});

  final String? fotoUrl;

  @override
  Widget build(BuildContext context) {
    final String? url = fotoUrl?.trim();
    if (url == null || url.isEmpty) {
      return const SaberPhotoPlaceholder(size: 64);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(SaberRadius.sm),
      child: Image.network(
        url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const SaberPhotoPlaceholder(size: 64),
      ),
    );
  }
}
