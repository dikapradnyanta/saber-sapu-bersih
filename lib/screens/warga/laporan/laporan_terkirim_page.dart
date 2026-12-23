import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'widgets/hero_terkirim.dart';
import 'widgets/kartu_struk.dart';
import 'widgets/proses_selanjutnya.dart';

/// Layar berhasil setelah laporan dikirim.
class LaporanTerkirimPage extends StatelessWidget {
  const LaporanTerkirimPage({super.key, required this.nomorTiket});

  /// Nomor tiket laporan yang baru dibuat.
  final String nomorTiket;

  @override
  Widget build(BuildContext context) {
    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const HeroTerkirim(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                ),
                child: Column(
                  children: [
                    KartuStruk(nomorTiket: nomorTiket),
                    const SizedBox(height: SaberSpacing.xl),
                    const ProsesSelanjutnya(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SaberSpacing.pageMargin,
                0,
                SaberSpacing.pageMargin,
                SaberSpacing.xxl,
              ),
              child: Column(
                children: [
                  SaberPrimaryButton(
                    label: 'Pantau Status Laporan',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(height: SaberSpacing.md),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
                        '/warga',
                        (Route<dynamic> _) => false,
                      ),
                      child: const Text('Kembali ke Beranda'),
                    ),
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

