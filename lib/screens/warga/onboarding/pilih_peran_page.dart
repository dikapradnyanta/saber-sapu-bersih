import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'widgets/kartu_peran.dart';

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
    // Aktivasi petugas (kode undangan atau formulir) terikat pada sesi akun,
    // sehingga pengguna diarahkan masuk/daftar dulu lalu diteruskan.
    Navigator.of(context).pushReplacementNamed(
      SaberRoutes.login,
      arguments:
          _dipilih == UserRole.petugas ? SaberRoutes.aktivasiPetugas : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SaberScaffold(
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
                        Image.asset(
                          'assets/img/saber_icon_white.png',
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: SaberSpacing.md),
                        Text(
                          'Pilih peranmu di SaBer',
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
                    KartuPeran(
                      ikon: Icons.person_pin_circle,
                      judul: 'Warga',
                      deskripsi: 'Lapor sampah liar dengan foto & GPS, pantau status, dan raih poin.',
                      dipilih: _dipilih == UserRole.warga,
                      onTap: () => setState(() => _dipilih = UserRole.warga),
                    ),
                    const SizedBox(height: SaberSpacing.lg),
                    KartuPeran(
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

