import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Header halaman terakhir: penanda "3 dari 3".
class HeaderHitung extends StatelessWidget {
  const HeaderHitung({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(
        SaberSpacing.pageMargin,
        SaberSpacing.md,
        SaberSpacing.pageMargin,
        0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SaberBrandMark(),
          Text(
            '3 dari 3',
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w600,
              color: SaberColors.textVariant,
            ),
          ),
        ],
      ),
    );
  }
}
