import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Tombol tengah yang melayang: lingkaran hijau dengan ikon kamera.
class TombolLapor extends StatelessWidget {
  const TombolLapor({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed('/form-laporan'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              margin: const EdgeInsets.only(bottom: SaberSpacing.xs),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: SaberColors.primaryDark,
                shape: BoxShape.circle,
                border: Border.all(color: SaberColors.surface, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x4D03AB12),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.photo_camera_outlined,
                size: 20,
                color: SaberColors.onPrimary,
              ),
            ),
            Text(
              'Lapor',
              style: SaberTypography.labelSm.copyWith(
                color: SaberColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
