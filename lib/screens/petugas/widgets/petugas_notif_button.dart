import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Tombol lonceng notifikasi di header halaman petugas, dengan titik merah
/// opsional saat ada notifikasi belum dibaca.
class PetugasNotifButton extends StatelessWidget {
  const PetugasNotifButton({
    super.key,
    this.adaBelumDibaca = false,
    this.onPressed,
  });

  final bool adaBelumDibaca;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SaberHeaderIconButton(
          ikon: Icons.notifications_none,
          onPressed: onPressed ??
              () => Navigator.of(context).pushNamed(SaberRoutes.notifikasi),
        ),
        if (adaBelumDibaca)
          Positioned(
            top: 8,
            right: 9,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: SaberColors.statusTerlambat,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }
}
