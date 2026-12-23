import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Indikator halaman onboarding.
class SaberPageDots extends StatelessWidget {
  const SaberPageDots({
    super.key,
    required this.count,
    required this.activeIndex,
    required this.activeColor,
    required this.inactiveColor,
  });

  final int count;
  final int activeIndex;
  final Color activeColor;
  final Color inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (int i) {
        final bool aktif = i == activeIndex;
        return Container(
          width: aktif ? 24 : 8,
          height: 8,
          margin: const EdgeInsets.only(right: SaberSpacing.sm),
          decoration: BoxDecoration(
            color: aktif ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
