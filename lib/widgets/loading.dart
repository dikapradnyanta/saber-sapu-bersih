import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Penanda sedang memuat data.
///
/// Tanpa [pesan], hanya spinner di tengah layar. Dengan [pesan], spinner
/// hijau disertai teks di bawahnya.
class SaberLoading extends StatelessWidget {
  const SaberLoading({super.key, this.pesan});

  final String? pesan;

  @override
  Widget build(BuildContext context) {
    if (pesan == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: SaberColors.primary),
          const SizedBox(height: SaberSpacing.md),
          Text(pesan!),
        ],
      ),
    );
  }
}
