import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../../data/repository_scope.dart';

/// Halaman Ringkasan Admin Web (T33).
/// Menampilkan statistik dari view ringkasan admin (jumlah petugas, kontributor, pengajuan menunggu, dll).
class AdminRingkasanPage extends StatelessWidget {
  const AdminRingkasanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);

    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: FutureBuilder<List<Profile>>(
        future: repo.daftarProfil(),
        builder: (BuildContext context, AsyncSnapshot<List<Profile>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return SaberEmptyState(
              judul: 'Gagal memuat ringkasan',
              deskripsi: '${snapshot.error}',
              ikon: Icons.error_outline,
            );
          }

          final List<Profile> profiles = snapshot.data ?? [];
          final int totalPetugas = profiles.where((p) => p.role == UserRole.petugas).length;
          final int totalWarga = profiles.where((p) => p.role == UserRole.warga).length;
          final int totalAdmin = profiles.where((p) => p.role == UserRole.admin).length;

          return Padding(
            padding: const EdgeInsets.all(SaberSpacing.pageMargin),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SaberPageHeader(
                  judul: 'Ringkasan Sistem Admin',
                  subjudul: 'Statistik dan ringkasan aktivitas platform Saber Sapu Bersih',
                ),
                const SizedBox(height: SaberSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _AdminStatCard(
                        title: 'Total Petugas',
                        value: '$totalPetugas',
                        icon: Icons.security,
                        color: SaberColors.primary,
                      ),
                    ),
                    const SizedBox(width: SaberSpacing.md),
                    Expanded(
                      child: _AdminStatCard(
                        title: 'Total Warga / Kontributor',
                        value: '$totalWarga',
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: SaberSpacing.md),
                    Expanded(
                      child: _AdminStatCard(
                        title: 'Total Admin',
                        value: '$totalAdmin',
                        icon: Icons.admin_panel_settings,
                        color: Colors.purple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  const _AdminStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(SaberRadius.md),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: SaberSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13, color: SaberColors.textSecondary),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: SaberColors.textPrimary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shell Layout Responsif untuk Admin Web (T33).
class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key, required this.child, required this.currentRoute});

  final Widget child;
  final String currentRoute;

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar Navigasi
          Container(
            width: 260,
            color: const Color(0xFF1E293B),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Row(
                    children: [
                      const Icon(Icons.cleaning_services, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        'Saber Admin',
                        style: SaberTypography.titleLg.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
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
                        label: 'Ringkasan',
                        isSelected: widget.currentRoute == 'ringkasan',
                        onTap: () {
                          // Navigasi ke ringkasan
                        },
                      ),
                      _AdminNavItem(
                        icon: Icons.vpn_key,
                        label: 'Kode Undangan',
                        isSelected: widget.currentRoute == 'kode',
                        onTap: () {
                          // Navigasi ke kode undangan (T34)
                        },
                      ),
                      _AdminNavItem(
                        icon: Icons.how_to_reg,
                        label: 'Pengajuan Petugas',
                        isSelected: widget.currentRoute == 'pengajuan',
                        onTap: () {
                          // Navigasi ke pengajuan petugas (T35)
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(color: Colors.white24, height: 1),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextButton.icon(
                    onPressed: () {
                      // Logout admin
                    },
                    icon: const Icon(Icons.logout, color: Colors.redAccent),
                    label: const Text('Keluar', style: TextStyle(color: Colors.redAccent)),
                  ),
                ),
              ],
            ),
          ),
          // Area Konten Utama
          Expanded(
            child: widget.child,
          ),
        ],
      ),
    );
  }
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
          color: isSelected ? Colors.white.withOpacity(0.1) : Colors.transparent,
          child: Row(
            children: [
              Icon(icon, color: isSelected ? SaberColors.primary : Colors.white70, size: 20),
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
