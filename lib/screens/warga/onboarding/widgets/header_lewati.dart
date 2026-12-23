import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Header onboarding: logo SaBer di kiri, tombol Lewati di kanan.
class HeaderLewati extends StatelessWidget {
  const HeaderLewati({
    super.key,
    required this.onLewati,
    this.color = SaberColors.primaryDark,
  });

  final VoidCallback onLewati;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.md,
        SaberSpacing.pageMargin,
        0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SaberBrandMark(color: color),
          TextButton(
            onPressed: onLewati,
            style: TextButton.styleFrom(foregroundColor: color),
            child: Text(
              'Lewati',
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
