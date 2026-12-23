import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repository_scope.dart';
import 'admin_analitik_wilayah_page.dart';
import 'admin_bantuan_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_eskalasi_page.dart';
import 'admin_kode_undangan_page.dart';
import 'admin_laporan_masuk_page.dart';
import 'admin_pengajuan_petugas_page.dart';
import 'admin_pengaturan_page.dart';
import 'widgets/admin_shell_sidebar.dart';
import 'widgets/admin_shell_topbar.dart';

/// Layar admin web: sidebar di kiri, topbar, dan isi halaman di kanan.
///
/// Sesuai desain Stitch "Dashboard Web Admin": menu dipisah jadi MENU dan
/// UMUM, tiap halaman punya judul, deskripsi, dan tombol aksi.
class AdminHomePage extends StatefulWidget {
  const AdminHomePage({super.key, this.tabAwal = 0});

  /// Tab yang langsung dibuka, dipakai halaman eskalasi untuk kembali ke
  /// dashboard lewat tombol.
  final int tabAwal;

  @override
  State<AdminHomePage> createState() => _AdminHomePageState();
}

class _AdminHomePageState extends State<AdminHomePage> {
  late int _tab = widget.tabAwal;
  bool _sidebarTerbuka = false;

  static const List<String> _menu = [
    'Ringkasan',
    'Laporan Masuk',
    'Pengajuan Petugas',
    'Kode Undangan',
    'Analitik Wilayah',
  ];

  static const List<IconData> _ikonMenu = [
    Icons.grid_view_rounded,
    Icons.assignment_outlined,
    Icons.badge_outlined,
    Icons.vpn_key_outlined,
    Icons.bar_chart_rounded,
  ];

  static const List<String> _umum = ['Pengaturan', 'Bantuan', 'Keluar'];

  Future<void> _keluar() async {
    await SaberScope.of(context).keluar();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      kIsWeb ? '/admin-login' : '/login',
      (Route<void> r) => false,
    );
  }

  void _pilih(int index) {
    setState(() {
      _tab = index;
      _sidebarTerbuka = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final Profile? pengguna = SaberScope.of(context).penggunaSaatIni;
    final bool sempit = MediaQuery.sizeOf(context).width < 900;

    return Scaffold(
      backgroundColor: SaberColors.surfaceContainer,
      body: Stack(
        children: [
          Row(
            children: [
              if (!sempit) AdminShellSidebar(
                tab: _tab,
                menu: _menu,
                ikonMenu: _ikonMenu,
                umum: _umum,
                onPilih: _pilih,
                onKeluar: _keluar,
              ),
              Expanded(
                child: Column(
                  children: [
                    AdminShellTopbar(
                      pengguna: pengguna,
                      onMenu: sempit ? () => setState(() => _sidebarTerbuka = true) : null,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(SaberSpacing.xl),
                        child: _isi(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (sempit && _sidebarTerbuka)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black26,
                child: GestureDetector(
                  onTap: () => setState(() => _sidebarTerbuka = false),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: 260,
                      child: AdminShellSidebar(
                        tab: _tab,
                        menu: _menu,
                        ikonMenu: _ikonMenu,
                        umum: _umum,
                        onPilih: _pilih,
                        onKeluar: _keluar,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _isi() => switch (_tab) {
        1 => const AdminLaporanMasukPage(),
        2 => const AdminPengajuanPetugasPage(),
        3 => const AdminKodeUndanganPage(),
        4 => const AdminAnalitikWilayahPage(),
        5 => const AdminPengaturanPage(),
        6 => const AdminBantuanPage(),
        7 => const AdminEskalasiPage(),
        _ => AdminDashboardPage(
              onBukaEskalasi: () => _pilih(7),
              onBuatKode: () => _pilih(3),
            ),
      };
}
