import 'package:flutter/material.dart';

import 'buttons.dart';
import 'empty_state.dart';

/// Tampilan gagal memuat data, dengan tombol "Coba Lagi" bila diberi aksi.
class SaberErrorState extends StatelessWidget {
  const SaberErrorState({
    super.key,
    required this.judul,
    required this.pesan,
    this.onCobaLagi,
  });

  final String judul;
  final String pesan;
  final VoidCallback? onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return SaberEmptyState(
      judul: judul,
      deskripsi: pesan,
      ikon: Icons.error_outline,
      aksi: onCobaLagi == null
          ? null
          : SizedBox(
              width: 200,
              child: SaberPrimaryButton(
                label: 'Coba Lagi',
                onPressed: onCobaLagi,
              ),
            ),
    );
  }
}
