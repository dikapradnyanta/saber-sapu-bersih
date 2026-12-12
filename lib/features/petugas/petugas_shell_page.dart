import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repository_scope.dart';
import 'daftar_laporan_petugas_page.dart';
import 'detail_laporan_petugas_page.dart';
import 'peta_laporan_petugas_page.dart';

/// Kerangka layar petugas: daftar laporan dan peta tugas.
///
/// Daftar dan peta menampilkan data yang sama, jadi status yang berubah di
/// detail laporan membuat keduanya dimuat ulang.
class PetugasShellPage extends StatefulWidget {
  const PetugasShellPage({super.key});

  @override
  State<PetugasShellPage> createState() => _PetugasShellPageState();
}

class _PetugasShellPageState extends State<PetugasShellPage> {
  int _tab = 0;
  int _token = 0;

  UserRole get _peran =>
      SaberScope.of(context).penggunaSaatIni?.role ?? UserRole.petugas;

  Future<void> _bukaDetail(Report laporan) async {
    final Report? hasil = await Navigator.of(context).push<Report>(
      MaterialPageRoute<Report>(
        builder: (_) => DetailLaporanPetugasPage(
          laporan: laporan,
          peranPengguna: _peran,
          onStatusBerubah: (Report _) => setState(() {}),
        ),
      ),
    );
    if (hasil != null && mounted) {
      setState(() => _token++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: IndexedStack(
        index: _tab,
        children: [
          DaftarLaporanPetugasPage(
            refreshToken: _token,
            onTapLaporan: _bukaDetail,
          ),
          PetaLaporanPetugasPage(
            refreshToken: _token,
            onTapLaporan: _bukaDetail,
          ),
        ],
      ),
      bottomNavigationBar: _NavigasiPetugas(
        index: _tab,
        onUbah: (int i) => setState(() => _tab = i),
      ),
    );
  }
}

/// Navigasi bawah petugas: daftar laporan dan peta tugas.
class _NavigasiPetugas extends StatelessWidget {
  const _NavigasiPetugas({required this.index, required this.onUbah});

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
            children: [
              _Item(
                label: 'Laporan',
                ikon: Icons.assignment_outlined,
                aktif: index == 0,
                onTap: () => onUbah(0),
              ),
              _Item(
                label: 'Peta Tugas',
                ikon: Icons.map_outlined,
                aktif: index == 1,
                onTap: () => onUbah(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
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
