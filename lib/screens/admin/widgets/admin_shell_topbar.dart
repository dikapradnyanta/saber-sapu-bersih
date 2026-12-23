import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'admin_avatar.dart';

/// Topbar: pencarian, ikon pesan dan notifikasi, serta identitas admin.
class AdminShellTopbar extends StatelessWidget {
  const AdminShellTopbar({super.key, required this.pengguna, this.onMenu});

  final Profile? pengguna;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.xl, vertical: 14),
      decoration: const BoxDecoration(
        color: SaberColors.surface,
        border: Border(bottom: BorderSide(color: SaberColors.border)),
      ),
      child: Row(
        children: [
          if (onMenu != null) ...[
            IconButton(onPressed: onMenu, icon: const Icon(Icons.menu)),
            const SizedBox(width: SaberSpacing.sm),
          ],
          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: TextField(
                decoration: InputDecoration(
                  isDense: true,
                  hintText: 'Cari laporan atau kode...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: const Text('⌘F', style: TextStyle(fontSize: 12)),
                  filled: true,
                  fillColor: SaberColors.surfaceContainer,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(SaberRadius.sm),
                    borderSide: const BorderSide(color: SaberColors.border),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: SaberSpacing.lg),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.mail_outlined, size: 20),
            tooltip: 'Pesan masuk',
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none, size: 20),
            tooltip: 'Notifikasi',
          ),
          const SizedBox(width: SaberSpacing.sm),
          AdminAvatar(nama: pengguna?.nama ?? 'Admin', radius: 18),
          const SizedBox(width: SaberSpacing.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                pengguna?.nama ?? 'Admin DLHK',
                style: SaberTypography.labelLg.copyWith(
                  color: SaberColors.textPrimary,
                ),
              ),
              Text(
                pengguna?.id ?? 'admin@saber.id',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
