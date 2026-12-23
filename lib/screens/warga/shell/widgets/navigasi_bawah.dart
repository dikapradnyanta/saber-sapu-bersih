import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'tab_navigasi.dart';

/// Item tab untuk [NavigasiBawah].
class NavItem {
  const NavItem(this.label, this.ikon, {this.ikonBuilder});

  final String label;
  final IconData ikon;
  final Widget Function(bool aktif)? ikonBuilder;
}

/// Navigasi bawah adaptif untuk semua peran, dengan slot opsional di tengah.
class NavigasiBawah extends StatelessWidget {
  const NavigasiBawah({
    super.key,
    required this.index,
    required this.items,
    required this.onUbah,
    this.tengah,
  });

  final int index;
  final List<NavItem> items;
  final ValueChanged<int> onUbah;
  final Widget? tengah;

  @override
  Widget build(BuildContext context) {
    final int sisip = tengah == null ? -1 : items.length ~/ 2;
    return Container(
      decoration: const BoxDecoration(
        color: SaberColors.surface,
        border: Border(top: BorderSide(color: SaberColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            SaberSpacing.md,
            SaberSpacing.sm,
            SaberSpacing.md,
            SaberSpacing.sm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i == sisip) tengah!,
                TabNavigasi(
                  label: items[i].label,
                  ikon: items[i].ikon,
                  ikonKustom: items[i].ikonBuilder?.call(index == i),
                  aktif: index == i,
                  onTap: () => onUbah(i),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
