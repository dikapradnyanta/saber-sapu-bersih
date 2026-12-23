import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/services/cache_alamat.dart';
import 'package:saber/services/lokasi.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'widgets/baris_menu.dart';
import 'widgets/baris_notifikasi.dart';
import 'widgets/kartu_identitas.dart';
import 'widgets/ringkasan_kontribusi.dart';

/// Profil warga: identitas, ringkasan kontribusi, menu akun, dan bantuan.
///
/// Susunannya mengikuti desain Stitch: kartu identitas, tiga kartu
/// ringkasan, daftar "Akun & Preferensi", "Bantuan & Tentang", lalu tombol
/// keluar.
class ProfilWargaPage extends StatefulWidget {
  const ProfilWargaPage({super.key});

  @override
  State<ProfilWargaPage> createState() => _ProfilWargaPageState();
}

class _ProfilWargaPageState extends State<ProfilWargaPage> {
  /// Notifikasi status laporan.
  ///
  /// Shortcut: belum disimpan di server, jadi hanya berlaku selama aplikasi
  /// terbuka. Upgrade kalau pengaturannya perlu bertahan.
  bool _notifikasiAktif = true;
  String _kecamatan = 'Denpasar';
  String _jalan = '';

  @override
  void initState() {
    super.initState();
    _muatAlamat();
  }

  Future<void> _muatAlamat() async {
    final AlamatRingkas? tersimpan = await CacheAlamat.baca();
    if (tersimpan == null || !mounted) return;
    setState(() {
      _kecamatan = tersimpan.kecamatan;
      _jalan = tersimpan.jalan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);
    final String id = repo.idPengguna;
    final bool adalahPetugas = repo.penggunaSaatIni?.role == UserRole.petugas;

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: adalahPetugas ? 'Profil Petugas' : 'Profil Warga',
            subjudul: 'Akun & Pengaturan',
            trailing: SaberHeaderIconButton(
              ikon: Icons.notifications_none,
              onPressed: () => Navigator.of(context).pushNamed(SaberRoutes.notifikasi),
            ),
          ),
          Expanded(
            child: FutureBuilder<_DataProfil>(
              future: _muatData(repo, id, adalahPetugas),
              builder: (BuildContext context, AsyncSnapshot<_DataProfil> snapshot) {
                final _DataProfil data = snapshot.data ?? const _DataProfil();

                return ListView(
                  padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                  children: [
                    KartuIdentitas(
                      nama: data.profil?.nama ??
                          (adalahPetugas ? 'Petugas SaBer' : 'Warga SaBer'),
                      kecamatan: _kecamatan,
                      jalan: _jalan,
                    ),
                    if (!adalahPetugas) ...[
                      const SizedBox(height: SaberSpacing.lg),
                      RingkasanKontribusi(
                        jumlahLaporan: data.jumlahLaporan,
                        poin: data.profil?.poin ?? 0,
                        peringkat: data.peringkat,
                      ),
                    ],
                    const SizedBox(height: SaberSpacing.xl),
                    const Text(
                      'Akun & Preferensi',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        height: 22 / 16,
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    BarisMenu(
                      ikon: Icons.badge_outlined,
                      judul: 'Data Diri & Alamat',
                      onTap: () => _dialog(
                        'Data Diri & Alamat',
                        'Nama: ${data.profil?.nama ?? '-'}\n'
                        'Wilayah: $_kecamatan\n'
                        'Alamat: ${_jalan.isEmpty ? 'Belum terdeteksi' : _jalan}',
                      ),
                    ),
                    if (!adalahPetugas) ...[
                      const Divider(height: 1, color: SaberColors.border),
                      BarisMenu(
                        ikon: Icons.swap_horiz,
                        judul: 'Ganti Peran ke Petugas',
                        onTap: () =>
                            Navigator.of(context).pushNamed(SaberRoutes.aktivasiPetugas),
                      ),
                    ],
                    const Divider(height: 1, color: SaberColors.border),
                    BarisNotifikasi(
                      aktif: _notifikasiAktif,
                      onUbah: (bool v) => setState(() => _notifikasiAktif = v),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    const Text(
                      'Bantuan & Tentang',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16,
                        height: 22 / 16,
                        fontWeight: FontWeight.w600,
                        color: SaberColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    BarisMenu(
                      ikon: Icons.help_outline,
                      judul: 'Panduan Pelaporan',
                      onTap: () => _dialog(
                        'Panduan Pelaporan',
                        '1. Ambil foto tumpukan sampah dari kamera.\n'
                        '2. Pilih titik lokasi di peta.\n'
                        '3. Pilih jenis sampah dan isi catatan.\n'
                        '4. Tekan "Kirim Laporan".\n'
                        'Laporan tuntas diangkut akan mendapat +10 poin.',
                      ),
                    ),
                    const Divider(height: 1, color: SaberColors.border),
                    BarisMenu(
                      ikon: Icons.info_outline,
                      judul: 'Tentang SaBer',
                      nilai: 'v1.0.0',
                      onTap: () => _dialog(
                        'Tentang SaBer',
                        'SaBer (Sapu Bersih Sampah Liar)\n'
                        'Versi 1.0.0\n'
                        'Laporan sampah liar dari warga, ditangani petugas kota.',
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    OutlinedButton.icon(
                      onPressed: () async {
                        await repo.keluar();
                        if (!context.mounted) return;
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          SaberRoutes.login,
                          (Route<void> _) => false,
                        );
                      },
                      icon: const Icon(Icons.logout, size: 18),
                      label: const Text('Keluar dari Akun'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SaberColors.statusTerlambat,
                        side: BorderSide(
                          color: SaberColors.statusTerlambat.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Tampilkan isi pendek dalam dialog.
  void _dialog(String judul, String isi) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: Text(judul, style: SaberTypography.titleLg),
        content: Text(isi, style: SaberTypography.bodyMd),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  /// Ambil profil, jumlah laporan, dan peringkat pengguna sekaligus.
  Future<_DataProfil> _muatData(
    SaberRepository repo,
    String id,
    bool adalahPetugas,
  ) async {
    final Profile? profil = await repo.profil(id);
    if (adalahPetugas) {
      return _DataProfil(profil: profil);
    }
    final List<Profile> papan = await repo.daftarProfil();
    final List<Report> laporan = await repo.laporanSaya(id);

    // Papan peringkat hanya menghitung warga, sama seperti halaman Peringkat.
    papan
      ..removeWhere((Profile p) => p.role != UserRole.warga)
      ..sort((Profile a, Profile b) => b.poin.compareTo(a.poin));
    final int peringkat = papan.indexWhere((Profile p) => p.id == id) + 1;

    return _DataProfil(
      profil: profil,
      jumlahLaporan: laporan.length,
      peringkat: peringkat > 0 ? peringkat : null,
    );
  }
}

/// Data profil yang dipakai layar.
class _DataProfil {
  const _DataProfil({
    this.profil,
    this.jumlahLaporan = 0,
    this.peringkat,
  });

  final Profile? profil;
  final int jumlahLaporan;

  /// Peringkat pengguna, null kalau belum ada di papan peringkat.
  final int? peringkat;
}

