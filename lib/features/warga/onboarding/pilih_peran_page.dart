import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';

/// Layar中选择 peran warga atau petugas.
class PilihPeranPage extends StatefulWidget {
  const PilihPeranPage({super.key});

  @override
  State<PilihPeranPage> createState() => _PilihPeranPageState();
}

class _PilihPeranPageState extends State<PilihPeranPage> {
  /// Desain Stitch sudah menandai peran warga sebagai pilihan awal.
  UserRole _dipilih = UserRole.warga;

  void _lanjutkan() {
    // Petugas belum punya peran aktif, jadi lewat jalur pengajuan atau kode
    // undangan. Warga langsung masuk ke layar akun.
    if (_dipilih == UserRole.petugas) {
      Navigator.of(context).pushReplacementNamed('/aktivasi-petugas');
      return;
    }
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: SaberColors.primaryDark,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: SaberHeaderBackground(scrim: 0.55),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SaberWaveEdge(
                      color: SaberColors.surface,
                      wave: SaberWave.tipis,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      SaberSpacing.pageMargin,
                      SaberSpacing.xxl,
                      SaberSpacing.pageMargin,
                      SaberSpacing.xxl,
                    ),
                    child: Column(
                      children: [
                        SvgPicture.asset(
                          'assets/img/saber_logo_white.svg',
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: SaberSpacing.md),
                        Text(
                          'Pilih peranmu di Saber',
                          textAlign: TextAlign.center,
                          style: SaberTypography.headlineLg.copyWith(color: SaberColors.onPrimary),
                        ),
                        const SizedBox(height: SaberSpacing.sm),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Text(
                            'Tentukan peranmu untuk mulai melapor atau menindaklanjuti sampah liar.',
                            textAlign: TextAlign.center,
                            style: SaberTypography.bodyMd.copyWith(color: SaberColors.onPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                child: Column(
                  children: [
                    _KartuPeran(
                      ikon: Icons.person_pin_circle,
                      judul: 'Warga',
                      deskripsi: 'Lapor sampah liar dengan foto & GPS, pantau status, dan raih poin.',
                      dipilih: _dipilih == UserRole.warga,
                      onTap: () => setState(() => _dipilih = UserRole.warga),
                    ),
                    const SizedBox(height: SaberSpacing.lg),
                    _KartuPeran(
                      ikon: Icons.local_shipping,
                      judul: 'Petugas',
                      deskripsi: 'Verifikasi laporan masuk, lihat peta titik, dan perbarui status hingga selesai.',
                      dipilih: _dipilih == UserRole.petugas,
                      onTap: () => setState(() => _dipilih = UserRole.petugas),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SaberSpacing.pageMargin,
                0,
                SaberSpacing.pageMargin,
                SaberSpacing.xl,
              ),
              child: Column(
                children: [
                  SaberPrimaryButton(
                    label: _dipilih == UserRole.petugas
                        ? 'Aktifkan sebagai Petugas'
                        : 'Lanjutkan sebagai Warga',
                    onPressed: _lanjutkan,
                  ),
                  const SizedBox(height: SaberSpacing.md),
                  Text(
                    'Peran Petugas memerlukan kode undangan atau verifikasi admin.',
                    textAlign: TextAlign.center,
                    style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kartu pilihan peran.
class _KartuPeran extends StatelessWidget {
  const _KartuPeran({
    required this.ikon,
    required this.judul,
    required this.deskripsi,
    required this.dipilih,
    required this.onTap,
  });

  final IconData ikon;
  final String judul;
  final String deskripsi;
  final bool dipilih;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: dipilih ? SaberColors.surfaceContainer : SaberColors.surface,
      borderRadius: BorderRadius.circular(SaberRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(SaberRadius.lg),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(SaberSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(SaberRadius.lg),
            border: Border.all(
              color: dipilih ? SaberColors.primary : SaberColors.border,
              width: dipilih ? 1.5 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          ikon,
                          size: 22,
                          color: dipilih ? SaberColors.primaryDark : SaberColors.textVariant,
                        ),
                        const SizedBox(width: SaberSpacing.sm),
                        Text(
                          judul,
                          style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Text(
                      deskripsi,
                      style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: SaberSpacing.md),
              Icon(
                dipilih ? Icons.check_circle : Icons.radio_button_unchecked,
                size: 22,
                color: dipilih ? SaberColors.primaryDark : SaberColors.disabled,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
