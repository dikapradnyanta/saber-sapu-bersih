import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'admin_shell_label.dart';
import 'admin_shell_menu_item.dart';

/// Sidebar putih: brand, grup MENU, grup UMUM, dan kartu aplikasi petugas.
class AdminShellSidebar extends StatelessWidget {
  const AdminShellSidebar({
    super.key,
    required this.tab,
    required this.menu,
    required this.ikonMenu,
    required this.umum,
    required this.onPilih,
    required this.onKeluar,
  });

  final int tab;
  final List<String> menu;
  final List<IconData> ikonMenu;
  final List<String> umum;
  final ValueChanged<int> onPilih;
  final VoidCallback onKeluar;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 260,
      decoration: const BoxDecoration(
        color: SaberColors.surface,
        border: Border(right: BorderSide(color: SaberColors.border)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Row(
                children: [
                  Image.asset(
                    'assets/img/saber_icon.png',
                    width: 34,
                    height: 34,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'SaBer',
                    style: SaberTypography.titleLg.copyWith(
                      color: SaberColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            AdminShellLabel('MENU'),
            for (int i = 0; i < menu.length; i++)
              AdminShellMenuItem(
                ikon: ikonMenu[i],
                label: menu[i],
                aktif: tab == i,
                onTap: () => onPilih(i),
              ),
            const SizedBox(height: SaberSpacing.lg),
            AdminShellLabel('UMUM'),
            AdminShellMenuItem(
              ikon: Icons.settings_outlined,
              label: umum[0],
              aktif: tab == 5,
              onTap: () => onPilih(5),
            ),
            AdminShellMenuItem(
              ikon: Icons.help_outline,
              label: umum[1],
              aktif: tab == 6,
              onTap: () => onPilih(6),
            ),
            AdminShellMenuItem(
              ikon: Icons.logout,
              label: umum[2],
              onTap: onKeluar,
              warna: SaberColors.statusTerlambat,
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(SaberSpacing.lg),
              child: Container(
                padding: const EdgeInsets.all(SaberSpacing.lg),
                decoration: BoxDecoration(
                  color: SaberColors.primaryDark,
                  borderRadius: BorderRadius.circular(SaberRadius.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.smartphone,
                      color: SaberColors.onPrimary,
                      size: 20,
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Text(
                      'Aplikasi Petugas',
                      style: SaberTypography.titleMd.copyWith(
                        color: SaberColors.onPrimary,
                      ),
                    ),
                    Text(
                      'Pantau titik langsung di lapangan',
                      style: SaberTypography.labelSm.copyWith(
                        color: SaberColors.onPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: () {},
                        style: OutlinedButton.styleFrom(
                          foregroundColor: SaberColors.onPrimary,
                          side: const BorderSide(color: SaberColors.onPrimary),
                        ),
                        child: const Text('Unduh APK'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
