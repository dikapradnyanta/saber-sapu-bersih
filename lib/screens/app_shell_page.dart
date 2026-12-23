import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/screens/petugas/daftar_laporan_petugas_page.dart';
import 'package:saber/screens/petugas/detail_laporan_petugas_page.dart';
import 'package:saber/screens/petugas/peta_laporan_petugas_page.dart';
import 'package:saber/screens/warga/beranda/beranda_warga_page.dart';
import 'package:saber/screens/warga/peringkat/peringkat_warga_page.dart';
import 'package:saber/screens/warga/profil/profil_warga_page.dart';
import 'package:saber/screens/warga/riwayat/riwayat_laporan_page.dart';
import 'package:saber/screens/warga/shell/widgets/navigasi_bawah.dart';
import 'package:saber/screens/warga/shell/widgets/tombol_lapor.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/widgets.dart';

/// Kerangka layar utama adaptif untuk warga dan petugas.
class AppShellPage extends StatefulWidget {
  const AppShellPage({super.key, this.peran, this.awal = 0});

  /// Peran eksplisit; jika null, diambil dari profil aktif.
  final UserRole? peran;
  final int awal;

  @override
  State<AppShellPage> createState() => _AppShellPageState();
}

class _AppShellPageState extends State<AppShellPage> {
  late int _index = widget.awal;
  int _token = 0;

  UserRole get _peran =>
      widget.peran ??
      SaberScope.of(context).penggunaSaatIni?.role ??
      UserRole.warga;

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
    final bool petugas = _peran == UserRole.petugas;
    final List<Widget> halaman = petugas
        ? <Widget>[
            DaftarLaporanPetugasPage(
              refreshToken: _token,
              onTapLaporan: _bukaDetail,
            ),
            PetaLaporanPetugasPage(
              refreshToken: _token,
              onTapLaporan: _bukaDetail,
            ),
            const ProfilWargaPage(),
          ]
        : <Widget>[
            BerandaWargaPage(onBukaTab: (int i) => setState(() => _index = i)),
            const RiwayatLaporanPage(),
            const PeringkatWargaPage(),
            const ProfilWargaPage(),
          ];
    final List<NavItem> items = petugas
        ? const [
            NavItem('Laporan', Icons.assignment_outlined),
            NavItem('Peta Tugas', Icons.map_outlined),
            NavItem('Profil', Icons.person_outline),
          ]
        : const [
            NavItem('Beranda', Icons.home_outlined),
            NavItem('Laporan', Icons.assignment_outlined),
            NavItem('Peringkat', Icons.emoji_events_outlined),
            NavItem('Profil', Icons.person_outline),
          ];
    final int aktif = _index.clamp(0, halaman.length - 1);

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: IndexedStack(index: aktif, children: halaman),
      bottomNavigationBar: NavigasiBawah(
        index: aktif,
        items: items,
        tengah: petugas ? null : const TombolLapor(),
        onUbah: (int i) => setState(() => _index = i),
      ),
    );
  }
}
