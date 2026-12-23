import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/models.dart';
import 'package:saber/services/repositories.dart';
import 'package:saber/services/repository_scope.dart';
import 'auth_mode.dart';
import 'widgets/field_auth.dart';
import 'widgets/header_auth.dart';

export 'auth_mode.dart';

/// Layar masuk dan daftar akun warga.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key, this.modeAwal = AuthMode.masuk});

  final AuthMode modeAwal;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  late AuthMode _mode = widget.modeAwal;

  final TextEditingController _nama = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _sandi = TextEditingController();
  final TextEditingController _konfirmasi = TextEditingController();

  bool _sandiTerlihat = false;
  bool _konfirmasiTerlihat = false;
  bool _mengirim = false;
  bool _lanjutKeAktivasi = false;

  bool get _tujuanAktivasi =>
      _lanjutKeAktivasi ||
      ModalRoute.of(context)?.settings.arguments == SaberRoutes.aktivasiPetugas;

  @override
  void dispose() {
    _nama.dispose();
    _email.dispose();
    _sandi.dispose();
    _konfirmasi.dispose();
    super.dispose();
  }

  bool get _daftar => _mode == AuthMode.daftar;

  String? _validasi() {
    if (_daftar && _nama.text.trim().isEmpty) return 'Nama lengkap wajib diisi';
    if (_email.text.trim().isEmpty) return 'Email wajib diisi';
    if (_sandi.text.isEmpty) return 'Kata sandi wajib diisi';
    if (_daftar && _sandi.text != _konfirmasi.text) {
      return 'Konfirmasi kata sandi tidak sama';
    }
    return null;
  }

  Future<void> _kirim() async {
    final String? galat = _validasi();
    if (galat != null) {
      _tampilkan(galat);
      return;
    }
    setState(() => _mengirim = true);
    final SaberRepository repo = SaberScope.of(context);
    try {
      final Profile profil = _daftar
          ? await repo.daftarAkun(
              nama: _nama.text.trim(),
              email: _email.text.trim(),
              sandi: _sandi.text,
            )
          : await repo.masuk(email: _email.text.trim(), sandi: _sandi.text);
      if (!mounted) return;
      final String ruteTujuan =
          profil.role == UserRole.warga && _tujuanAktivasi
              ? SaberRoutes.aktivasiPetugas
              : ruteUntukPeran(profil.role);
      Navigator.of(context).pushReplacementNamed(ruteTujuan);
    } on AuthException catch (e) {
      if (mounted) _tampilkan(e.pesan);
    } catch (_) {
      if (mounted) _tampilkan('Gagal masuk. Coba lagi.');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  void _tampilkan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  @override
  Widget build(BuildContext context) {
    return SaberScaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const HeaderAuth(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SaberSpacing.pageMargin,
                  SaberSpacing.lg,
                  SaberSpacing.pageMargin,
                  SaberSpacing.xxl,
                ),
                child: Column(
                  children: [
                    Text(
                      _daftar ? 'Daftar' : 'Selamat datang kembali',
                      textAlign: TextAlign.center,
                      style: SaberTypography.headlineLg.copyWith(
                        color: SaberColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.xs),
                    Text(
                      _daftar
                          ? 'Buat akun SaBer baru untuk melapor'
                          : 'Masuk ke akun SaBer kamu',
                      textAlign: TextAlign.center,
                      style: SaberTypography.bodyMd.copyWith(
                        color: SaberColors.textVariant,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    SaberPillTabs(
                      children: [
                        SaberPillTab(
                          label: 'Masuk',
                          aktif: !_daftar,
                          onTap: () => setState(() => _mode = AuthMode.masuk),
                        ),
                        SaberPillTab(
                          label: 'Daftar baru',
                          aktif: _daftar,
                          onTap: () => setState(() => _mode = AuthMode.daftar),
                        ),
                      ],
                    ),
                    if (_tujuanAktivasi) ...[
                      const SizedBox(height: SaberSpacing.md),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(SaberSpacing.md),
                        decoration: BoxDecoration(
                          color: SaberColors.primaryTint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Masuk atau daftar akun terlebih dahulu, lalu lanjutkan aktivasi kode undangan petugas.',
                          style: SaberTypography.labelSm.copyWith(
                            color: SaberColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: SaberSpacing.xl),
                    if (_daftar) ...[
                      FieldAuth(
                        ikon: Icons.person,
                        hint: 'Nama lengkap',
                        controller: _nama,
                      ),
                      const SizedBox(height: SaberSpacing.md),
                    ],
                    FieldAuth(
                      ikon: Icons.mail,
                      hint: 'made.putra@gmail.com',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    FieldAuth(
                      ikon: Icons.lock,
                      hint: 'Kata sandi',
                      controller: _sandi,
                      obscure: !_sandiTerlihat,
                      onToggleLihat: () =>
                          setState(() => _sandiTerlihat = !_sandiTerlihat),
                    ),
                    if (_daftar) ...[
                      const SizedBox(height: SaberSpacing.md),
                      FieldAuth(
                        ikon: Icons.lock,
                        hint: 'Konfirmasi kata sandi',
                        controller: _konfirmasi,
                        obscure: !_konfirmasiTerlihat,
                        onToggleLihat: () => setState(
                          () => _konfirmasiTerlihat = !_konfirmasiTerlihat,
                        ),
                      ),
                    ] else ...[
                      const SizedBox(height: SaberSpacing.sm),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/lupa-sandi'),
                          child: Text(
                            'Lupa kata sandi?',
                            style: SaberTypography.labelSm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: SaberColors.textVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: SaberSpacing.lg),
                    SaberPrimaryButton(
                      label: _mengirim
                          ? 'Memproses...'
                          : (_daftar ? 'Daftar' : 'Masuk'),
                      onPressed: _mengirim ? null : _kirim,
                    ),
                    const SizedBox(height: SaberSpacing.lg),
                    Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _daftar ? 'Sudah punya akun?' : 'Belum punya akun?',
                              style: SaberTypography.labelSm
                                  .copyWith(color: SaberColors.textVariant),
                            ),
                            TextButton(
                              onPressed: () => setState(
                                () => _mode = _daftar ? AuthMode.masuk : AuthMode.daftar,
                              ),
                              child: Text(
                                _daftar ? 'Masuk' : 'Daftar',
                                style: SaberTypography.labelSm.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: SaberColors.primaryDark,
                                ),
                              ),
                            ),
                          ],
                        ),
                        TextButton(
                          onPressed: () {
                            if (SaberScope.of(context).penggunaSaatIni != null) {
                              Navigator.of(context)
                                  .pushNamed(SaberRoutes.aktivasiPetugas);
                              return;
                            }
                            setState(() => _lanjutKeAktivasi = true);
                            _tampilkan(
                              'Masuk atau daftar akun dulu untuk memakai kode undangan petugas.',
                            );
                          },
                          child: Text(
                            'Gunakan kode undangan petugas',
                            style: SaberTypography.labelSm.copyWith(
                              color: SaberColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

