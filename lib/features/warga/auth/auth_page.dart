import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/app_router.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';
import '../../../data/models.dart';
import '../../../data/repositories.dart';
import '../../../data/repository_scope.dart';

/// Mode layar masuk dan daftar.
enum AuthMode { masuk, daftar }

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
      Navigator.of(context).pushReplacementNamed(ruteUntukPeran(profil.role));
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
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const _HeaderAuth(),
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
                          ? 'Buat akun Saber baru untuk melapor'
                          : 'Masuk ke akun Saber kamu',
                      textAlign: TextAlign.center,
                      style: SaberTypography.bodyMd.copyWith(
                        color: SaberColors.textVariant,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    _SwitcherAuth(
                      mode: _mode,
                      onUbah: (AuthMode mode) => setState(() => _mode = mode),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    if (_daftar) ...[
                      _FieldAuth(
                        ikon: Icons.person,
                        hint: 'Nama lengkap',
                        controller: _nama,
                      ),
                      const SizedBox(height: SaberSpacing.md),
                    ],
                    _FieldAuth(
                      ikon: Icons.mail,
                      hint: 'made.putra@gmail.com',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    _FieldAuth(
                      ikon: Icons.lock,
                      hint: 'Kata sandi',
                      controller: _sandi,
                      obscure: !_sandiTerlihat,
                      onToggleLihat: () =>
                          setState(() => _sandiTerlihat = !_sandiTerlihat),
                    ),
                    if (_daftar) ...[
                      const SizedBox(height: SaberSpacing.md),
                      _FieldAuth(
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
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/aktivasi-petugas'),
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

/// Kepala halaman auth: emblem Saber di atas latar hijau tua bergelombang.
class _HeaderAuth extends StatelessWidget {
  const _HeaderAuth();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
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
              wave: SaberWave.naikHalus,
            ),
          ),
          Center(
            child: Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: SaberColors.surface,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                'assets/img/saber_logo.svg',
                width: 40,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: SaberSpacing.xl,
            left: SaberSpacing.pageMargin,
            child: Material(
              color: SaberColors.surface.withValues(alpha: 0.9),
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.of(context).maybePop(),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.chevron_left,
                    size: 20,
                    color: SaberColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pengalih Masuk / Daftar baru.
class _SwitcherAuth extends StatelessWidget {
  const _SwitcherAuth({required this.mode, required this.onUbah});

  final AuthMode mode;
  final ValueChanged<AuthMode> onUbah;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: SaberColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SaberColors.border),
      ),
      child: Row(
        children: [
          _TombolSwitch(
            label: 'Masuk',
            aktif: mode == AuthMode.masuk,
            onTap: () => onUbah(AuthMode.masuk),
          ),
          _TombolSwitch(
            label: 'Daftar baru',
            aktif: mode == AuthMode.daftar,
            onTap: () => onUbah(AuthMode.daftar),
          ),
        ],
      ),
    );
  }
}

class _TombolSwitch extends StatelessWidget {
  const _TombolSwitch({required this.label, required this.aktif, required this.onTap});

  final String label;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? SaberColors.primaryDark : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: SaberTypography.labelSm.copyWith(
              fontWeight: FontWeight.w600,
              color: aktif ? SaberColors.onPrimary : SaberColors.textVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// Field isian dengan ikon di kiri, tinggi 48, radius kecil.
class _FieldAuth extends StatelessWidget {
  const _FieldAuth({
    required this.ikon,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
    this.onToggleLihat,
  });

  final IconData ikon;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final VoidCallback? onToggleLihat;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
          filled: true,
          fillColor: SaberColors.surfaceContainer,
          prefixIcon: Icon(ikon, size: 20, color: SaberColors.primaryDark),
          suffixIcon: onToggleLihat == null
              ? null
              : IconButton(
                  onPressed: onToggleLihat,
                  icon: Icon(
                    obscure ? Icons.visibility_off : Icons.visibility,
                    size: 20,
                    color: SaberColors.textVariant,
                  ),
                ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SaberRadius.sm),
            borderSide: const BorderSide(color: SaberColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SaberRadius.sm),
            borderSide: const BorderSide(color: SaberColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(SaberRadius.sm),
            borderSide: const BorderSide(color: SaberColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}
