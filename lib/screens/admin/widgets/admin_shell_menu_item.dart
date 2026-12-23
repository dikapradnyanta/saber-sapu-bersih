import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Satu baris menu di sidebar admin.
class AdminShellMenuItem extends StatelessWidget {
  const AdminShellMenuItem({
    super.key,
    required this.ikon,
    required this.label,
    required this.onTap,
    this.aktif = false,
    this.warna,
  });

  final IconData ikon;
  final String label;
  final VoidCallback onTap;
  final bool aktif;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    final Color foreground = warna ??
        (aktif ? SaberColors.primaryDark : SaberColors.textVariant);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: aktif ? SaberColors.primaryTint.withValues(alpha: 0.6) : null,
          border: Border(
            left: BorderSide(
              color: aktif ? SaberColors.primaryDark : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(ikon, size: 20, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SaberTypography.bodyMd.copyWith(
                  color: foreground,
                  fontWeight: aktif ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
