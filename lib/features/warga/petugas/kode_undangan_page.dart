import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Layar input kode undangan petugas.
///
/// Kode bersifat sekali pakai dan punya masa berlaku, jadi validasinya memakai
/// aturan di `lib/domain/invite_code.dart`.
class KodeUndanganPage extends StatefulWidget {
  const KodeUndanganPage({super.key});

  @override
  State<KodeUndanganPage> createState() => _KodeUndanganPageState();
}

class _KodeUndanganPageState extends State<KodeUndanganPage> {
  final TextEditingController _kode = TextEditingController();

  bool _memproses = false;

  @override
  void dispose() {
    _kode.dispose();
    super.dispose();
  }

  void _pesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _verifikasi() async {
    if (_memproses) return;

    final String kode = _kode.text.trim();
    if (kode.length < 4) {
      _pesan('Masukkan kode undangan lengkap.');
      return;
    }

    setState(() => _memproses = true);
    final SaberRepository repo = SaberScope.of(context);
    final bool sah = await repo.pakaiKodeUndangan(kode: kode, userId: 'warga-1');
    if (!mounted) return;
    setState(() => _memproses = false);

    if (!sah) {
      _pesan('Kode tidak dikenal, sudah dipakai, atau sudah kedaluwarsa.');
      return;
    }

    _pesan('Peran petugas aktif. Selamat datang di Saber.');
    Navigator.of(context).pushReplacementNamed('/warga');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Column(
        children: [
          SaberPageHeader(
            judul: 'Kode Undangan',
            subjudul: 'Kode sekali pakai dari admin',
            leading: SaberHeaderIconButton(
              ikon: Icons.chevron_left,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(SaberSpacing.pageMargin),
              children: [
                const SizedBox(height: SaberSpacing.xl),
                const Icon(
                  Icons.vpn_key_outlined,
                  size: 32,
                  color: SaberColors.primaryDark,
                ),
                const SizedBox(height: SaberSpacing.lg),
                Text(
                  'Masukkan kode undangan',
                  textAlign: TextAlign.center,
                  style: SaberTypography.headlineLg.copyWith(
                    color: SaberColors.textPrimary,
                  ),
                ),
                const SizedBox(height: SaberSpacing.sm),
                Text(
                  'Kode berlaku 7 hari dan hanya bisa dipakai satu akun.',
                  textAlign: TextAlign.center,
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.textVariant,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xl),
                TextField(
                  controller: _kode,
                  maxLength: 8,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  style: SaberTypography.monoMd.copyWith(
                    fontSize: 22,
                    color: SaberColors.textPrimary,
                    letterSpacing: 6,
                  ),
                  decoration: InputDecoration(
                    hintText: 'SB2026',
                    hintStyle: SaberTypography.monoMd.copyWith(
                      fontSize: 22,
                      color: SaberColors.textSecondary,
                      letterSpacing: 6,
                    ),
                    counterText: '',
                    filled: true,
                    fillColor: SaberColors.surfaceContainer,
                  ),
                ),
                const SizedBox(height: SaberSpacing.xl),
                SaberPrimaryButton(
                  label: 'Verifikasi kode',
                  onPressed: _memproses ? null : _verifikasi,
                ),
                const SizedBox(height: SaberSpacing.md),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).pushReplacementNamed('/pengajuan-petugas'),
                  child: Text(
                    'Belum punya kode? Ajukan sebagai petugas',
                    style: SaberTypography.labelSm.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SaberColors.secondary,
                    ),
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
