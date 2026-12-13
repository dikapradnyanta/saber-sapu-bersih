import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repository_scope.dart';
import 'admin_analitik_wilayah_page.dart';
import 'admin_bantuan_page.dart';
import 'admin_dashboard_page.dart';
import 'admin_eskalasi_page.dart';
import 'admin_kode_undangan_page.dart';
import 'admin_laporan_masuk_page.dart';
import 'admin_pengajuan_petugas_page.dart';
import 'admin_pengaturan_page.dart';
import 'admin_widgets.dart';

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
              if (!sempit) _Sidebar(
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
                    _Topbar(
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
                      child: _Sidebar(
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
        _ => AdminDashboardPage(onBukaEskalasi: () => _pilih(7)),
      };
}

/// Sidebar putih: brand, grup MENU, grup UMUM, dan kartu aplikasi petugas.
class _Sidebar extends StatelessWidget {
  const _Sidebar({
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
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: SaberColors.primaryDark,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.cleaning_services,
                      color: SaberColors.onPrimary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Saber',
                    style: SaberTypography.titleLg.copyWith(
                      color: SaberColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            _Label('MENU'),
            for (int i = 0; i < menu.length; i++)
              _MenuItem(
                ikon: ikonMenu[i],
                label: menu[i],
                aktif: tab == i,
                onTap: () => onPilih(i),
              ),
            const SizedBox(height: SaberSpacing.lg),
            _Label('UMUM'),
            _MenuItem(
              ikon: Icons.settings_outlined,
              label: umum[0],
              aktif: tab == 5,
              onTap: () => onPilih(5),
            ),
            _MenuItem(
              ikon: Icons.help_outline,
              label: umum[1],
              aktif: tab == 6,
              onTap: () => onPilih(6),
            ),
            _MenuItem(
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

class _Label extends StatelessWidget {
  const _Label(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, SaberSpacing.lg, 24, 8),
      child: Text(
        teks,
        style: SaberTypography.labelSm.copyWith(
          color: SaberColors.textVariant,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.ikon,
    required this.label,
    required this.onTap,
    this.aktif = false,
    this.warna,
  });

  final IconData ikon;
  final String label;
  final VoidCallback onTap;
  final bool aktif;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    final Color foreground = warna ??
        (aktif ? SaberColors.primaryDark : SaberColors.textVariant);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          color: aktif ? SaberColors.primaryTint.withValues(alpha: 0.6) : null,
          border: Border(
            left: BorderSide(
              color: aktif ? SaberColors.primaryDark : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(ikon, size: 20, color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SaberTypography.bodyMd.copyWith(
                  color: foreground,
                  fontWeight: aktif ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Topbar: pencarian, ikon pesan dan notifikasi, serta identitas admin.
class _Topbar extends StatelessWidget {
  const _Topbar({required this.pengguna, this.onMenu});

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
