import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/models.dart';
import 'package:saber/services/cache_alamat.dart';
import 'package:saber/services/lokasi.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/state/saber_state.dart';
import 'package:saber/widgets.dart';
import 'widgets/petugas_kpi_strip.dart';
import 'widgets/petugas_notif_button.dart';

/// Layar Profil Petugas sesuai desain Stitch `Profil Petugas`.
///
/// Menampilkan kartu identitas petugas, ringkasan kinerja 3 kolom,
/// pengaturan tugas (wilayah patroli, ganti peran ke warga, peringatan
/// tugas terlambat), dan tombol keluar akun.
class ProfilPetugasPage extends StatefulWidget {
  const ProfilPetugasPage({super.key});

  @override
  State<ProfilPetugasPage> createState() => _ProfilPetugasPageState();
}

class _ProfilPetugasPageState extends State<ProfilPetugasPage> {
  bool _peringatanTerlambat = true;
  String _wilayah = 'Denpasar Selatan';

  @override
  void initState() {
    super.initState();
    _muatWilayah();
  }

  Future<void> _muatWilayah() async {
    final AlamatRingkas? tersimpan = await CacheAlamat.baca();
    if (tersimpan == null || !mounted) return;
    if (tersimpan.kecamatan.trim().isNotEmpty) {
      setState(() => _wilayah = tersimpan.kecamatan);
    }
  }

  String _inisial(String nama) {
    final List<String> bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return 'PS';
    if (bagian.length == 1) return bagian.first[0].toUpperCase();
    return (bagian[0][0] + bagian[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final SaberRepository repo = SaberScope.of(context);
    final SaberState state = context.watch<SaberState>();
    final Profile? profil = repo.penggunaSaatIni;
    final String nama = profil?.nama.trim().isNotEmpty == true
        ? profil!.nama
        : 'Petugas SaBer';

    final int tuntas = state.laporan
        .where((Report r) => r.status == ReportStatus.selesai)
        .length;
    final int aktif = state.laporan
        .where((Report r) => !isTerminalStatus(r.status))
        .length;

    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          const SaberPageHeader(
            judul: 'Profil Petugas',
            subjudul: 'Akun & Wilayah Tugas',
            trailing: PetugasNotifButton(),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(SaberSpacing.pageMargin),
              children: [
                _KartuIdentitasPetugas(
                  inisial: _inisial(nama),
                  nama: nama,
                  wilayah: _wilayah,
                ),
                const SizedBox(height: SaberSpacing.lg),
                PetugasKpiStrip(
                  items: [
                    PetugasKpiItem(
                      nilai: '$tuntas',
                      label: 'Tuntas',
                      latar: SaberColors.primaryDark,
                      warnaTeks: SaberColors.onPrimary,
                    ),
                    PetugasKpiItem(
                      nilai: '$aktif',
                      label: 'Tugas Aktif',
                      latar: SaberColors.secondary,
                      warnaTeks: SaberColors.onPrimary,
                    ),
                    PetugasKpiItem(
                      nilai: '4.9',
                      label: 'Respons',
                      latar: SaberColors.primaryTint,
                      warnaTeks: SaberColors.primaryDark,
                      borderColor: SaberColors.primary.withValues(alpha: 0.3),
                    ),
                  ],
                ),
                const SizedBox(height: SaberSpacing.xl),
                Text(
                  'Pengaturan Tugas',
                  style: SaberTypography.titleMd.copyWith(
                    fontWeight: FontWeight.w600,
                    color: SaberColors.textPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xs),
                _BarisPengaturan(
                  ikon: Icons.map_outlined,
                  judul: 'Wilayah Patroli',
                  trailing: Text(
                    _wilayah,
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                  onTap: () => _tampilkanInfo(
                    'Wilayah Patroli',
                    'Pos tugas aktif saat ini berada di wilayah $_wilayah.',
                  ),
                ),
                const Divider(height: 1, color: SaberColors.border),
                _BarisPengaturan(
                  ikon: Icons.swap_horiz,
                  judul: 'Ganti Peran ke Warga',
                  trailing: const Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: SaberColors.textVariant,
                  ),
                  onTap: () => Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil(SaberRoutes.warga, (_) => false),
                ),
                const Divider(height: 1, color: SaberColors.border),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xs),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.notifications_active_outlined,
                        size: 20,
                        color: SaberColors.primaryDark,
                      ),
                      const SizedBox(width: SaberSpacing.md),
                      Expanded(
                        child: Text(
                          'Peringatan Tugas Terlambat',
                          style: SaberTypography.bodyMd.copyWith(
                            color: SaberColors.textPrimary,
                          ),
                        ),
                      ),
                      Switch.adaptive(
                        value: _peringatanTerlambat,
                        activeTrackColor: SaberColors.primary,
                        onChanged: (bool v) =>
                            setState(() => _peringatanTerlambat = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: SaberSpacing.xl),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    foregroundColor: SaberColors.statusTerlambat,
                    side: BorderSide(
                      color: SaberColors.statusTerlambat.withValues(alpha: 0.4),
                    ),
                  ),
                  onPressed: () async {
                    await repo.keluar();
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      SaberRoutes.login,
                      (_) => false,
                    );
                  },
                  icon: const Icon(Icons.logout, size: 18),
                  label: const Text('Keluar dari Akun'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _tampilkanInfo(String judul, String isi) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(judul),
        content: Text(isi, style: SaberTypography.bodyMd),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

class _KartuIdentitasPetugas extends StatelessWidget {
  const _KartuIdentitasPetugas({
    required this.inisial,
    required this.nama,
    required this.wilayah,
  });

  final String inisial;
  final String nama;
  final String wilayah;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        border: Border.all(color: SaberColors.border.withValues(alpha: 0.6)),
        boxShadow: [
          BoxShadow(
            color: SaberColors.textPrimary.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: SaberColors.primaryTint,
              shape: BoxShape.circle,
            ),
            child: Text(
              inisial,
              style: SaberTypography.titleLg.copyWith(
                color: SaberColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(width: SaberSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SaberTypography.titleLg.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Petugas Lapangan · Aktif',
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.secondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pos $wilayah',
                  style: SaberTypography.labelSm.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BarisPengaturan extends StatelessWidget {
  const _BarisPengaturan({
    required this.ikon,
    required this.judul,
    required this.trailing,
    required this.onTap,
  });

  final IconData ikon;
  final String judul;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: SaberSpacing.md),
        child: Row(
          children: [
            Icon(ikon, size: 20, color: SaberColors.primaryDark),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Text(
                judul,
                style: SaberTypography.bodyMd.copyWith(
                  color: SaberColors.textPrimary,
                ),
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
