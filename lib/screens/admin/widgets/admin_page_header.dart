import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Judul halaman, deskripsi singkat, dan tombol aksi di kanan.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({
    super.key,
    required this.judul,
    this.deskripsi,
    this.aksi = const <Widget>[],
  });

  final String judul;
  final String? deskripsi;
  final List<Widget> aksi;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                judul,
                style: SaberTypography.headlineLg.copyWith(
                  color: SaberColors.textPrimary,
                ),
              ),
              if (deskripsi != null) ...[
                const SizedBox(height: 4),
                Text(
                  deskripsi!,
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (aksi.isNotEmpty) ...[
          const SizedBox(width: SaberSpacing.lg),
          Wrap(spacing: SaberSpacing.sm, children: aksi),
        ],
      ],
    );
  }
}
