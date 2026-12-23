import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Wadah pengalih tab berbentuk pil: latar hijau muda dengan garis tipis.
///
/// Dipakai pengalih Masuk/Daftar, tab aktivasi petugas, dan filter riwayat.
class SaberPillTabs extends StatelessWidget {
  const SaberPillTabs({super.key, required this.children});

  /// Daftar [SaberPillTab] di dalamnya.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(children: children),
    );
  }
}

/// Satu tab di dalam [SaberPillTabs].
class SaberPillTab extends StatelessWidget {
  const SaberPillTab({
    super.key,
    required this.label,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? SaberColors.primaryDark : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: SaberTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: aktif ? SaberColors.onPrimary : SaberColors.textVariant,
            ),
          ),
        ),
      ),
    );
  }
}
