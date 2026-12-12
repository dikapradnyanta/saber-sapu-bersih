import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../../data/repository_scope.dart';

/// Halaman Ringkasan Admin Web (T33).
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
                      child: FutureBuilder<RingkasanAdmin?>(
                        future: repo.ringkasanAdmin(),
                        builder: (
                          BuildContext context,
                          AsyncSnapshot<RingkasanAdmin?> snapshot,
                        ) =>
                            _AdminStatCard(
                          title: 'Kontributor',
                          value:
                              '${snapshot.data?.jumlahKontributor ?? totalWarga}',
                          icon: Icons.people,
                          color: Colors.blue,
                        ),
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
              color: color.withValues(alpha: 0.1),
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

