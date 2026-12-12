import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/repository_scope.dart';
import 'admin_kode_undangan_page.dart';
import 'admin_pengajuan_petugas_page.dart';
import 'admin_ringkasan_page.dart';

/// Halaman admin web: sidebar di kiri dan isi halaman di kanan.
///
/// Isinya drei halaman: ringkasan, kode undangan, dan pengajuan petugas.
class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key});

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  static const List<String> _label = [
    'Ringkasan',
    'Kode Undangan',
    'Pengajuan Petugas',
  ];

  int _tab = 0;

  Future<void> _keluar() async {
    await SaberScope.of(context).keluar();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (Route<void> r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          Container(
            width: 260,
            color: const Color(0xFF1E293B),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.cleaning_services,
                        color: Colors.white,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Saber Admin',
                        style: SaberTypography.titleLg.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    children: [
                      _AdminNavItem(
                        icon: Icons.dashboard,
                        label: _label[0],
                        isSelected: _tab == 0,
                        onTap: () => setState(() => _tab = 0),
                      ),
                      _AdminNavItem(
                        icon: Icons.vpn_key,
                        label: _label[1],
                        isSelected: _tab == 1,
                        onTap: () => setState(() => _tab = 1),
                      ),
                      _AdminNavItem(
                        icon: Icons.how_to_reg,
                        label: _label[2],
                        isSelected: _tab == 2,
                        onTap: () => setState(() => _tab = 2),
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton.icon(
                    onPressed: _keluar,
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: const Text(
                      'Keluar',
                      style: TextStyle(color: Colors.redAccent),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _isi()),
        ],
      ),
    );
  }

  Widget _isi() => switch (_tab) {
        1 => const AdminKodeUndanganPage(),
        2 => const AdminPengajuanPetugasPage(),
        _ => const AdminRingkasanPage(),
      };
}

class _AdminNavItem extends StatelessWidget {
  const _AdminNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          color: isSelected
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.transparent,
          child: Row(
            children: [
              Icon(
                icon,
                color: isSelected ? SaberColors.primary : Colors.white70,
                size: 20,
              ),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
