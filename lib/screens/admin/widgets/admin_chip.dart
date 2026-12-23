import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Label status berwarna, contoh "Aktif" atau "Terlambat".
class AdminChip extends StatelessWidget {
  const AdminChip({
    super.key,
    required this.label,
    required this.warna,
    this.ikon,
  });

  final String label;
  final Color warna;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(SaberRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ikon != null) ...[
            Icon(ikon, size: 14, color: warna),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SaberTypography.labelSm.copyWith(
                color: warna,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
