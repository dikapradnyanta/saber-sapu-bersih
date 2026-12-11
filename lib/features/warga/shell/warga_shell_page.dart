import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../beranda/beranda_warga_page.dart';
import '../peringkat/peringkat_warga_page.dart';
import '../profil/profil_warga_page.dart';
import '../riwayat/riwayat_laporan_page.dart';

/// Kerangka layar warga dengan navigasi bawah lima tab.
class WargaShell extends StatefulWidget {
  const WargaShell({super.key, this.awal = 0});

  /// Indeks tab yang dibuka pertama.
  final int awal;

  @override
  State<WargaShell> createState() => _WargaShellState();
}

class _WargaShellState extends State<WargaShell> {
  late int _index = widget.awal;

  static const List<Widget> _halaman = [
    BerandaWargaPage(),
    RiwayatLaporanPage(),
    PeringkatWargaPage(),
    ProfilWargaPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: IndexedStack(index: _index, children: _halaman),
      bottomNavigationBar: _NavigasiBawah(
        index: _index,
        onUbah: (int i) => setState(() => _index = i),
      ),
    );
  }
}

/// Navigasi bawah sesuai desain Stitch: lima tab dengan tombol Lapor di tengah.
class _NavigasiBawah extends StatelessWidget {
  const _NavigasiBawah({required this.index, required this.onUbah});

  final int index;
  final ValueChanged<int> onUbah;

  @override
  Widget build(BuildContext context) {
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
              _Tab(
                label: 'Beranda',
                ikon: Icons.home_outlined,
                aktif: index == 0,
                onTap: () => onUbah(0),
              ),
              _Tab(
                label: 'Laporan',
                ikon: Icons.assignment_outlined,
                aktif: index == 1,
                onTap: () => onUbah(1),
              ),
              const _TombolLapor(),
              _Tab(
                label: 'Peringkat',
                ikon: Icons.emoji_events_outlined,
                aktif: index == 2,
                onTap: () => onUbah(2),
              ),
              _Tab(
                label: 'Profil',
                ikon: Icons.person_outline,
                aktif: index == 3,
                onTap: () => onUbah(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tab biasa: ikon di atas label.
class _Tab extends StatelessWidget {
  const _Tab({
    required this.label,
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  final String label;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color warna = aktif ? SaberColors.primaryDark : SaberColors.textVariant;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(ikon, size: 24, color: warna),
              const SizedBox(height: SaberSpacing.xs),
              Text(
                label,
                style: SaberTypography.labelSm.copyWith(color: warna),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol tengah yang melayang: lingkaran hijau dengan ikon kamera.
class _TombolLapor extends StatelessWidget {
  const _TombolLapor();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed('/form-laporan'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              margin: const EdgeInsets.only(bottom: SaberSpacing.xs),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: SaberColors.primaryDark,
                shape: BoxShape.circle,
                border: Border.all(color: SaberColors.surface, width: 4),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x4D2F7A2A),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.photo_camera_outlined,
                size: 20,
                color: SaberColors.onPrimary,
              ),
            ),
            Text(
              'Lapor',
              style: SaberTypography.labelSm.copyWith(
                color: SaberColors.primaryDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
