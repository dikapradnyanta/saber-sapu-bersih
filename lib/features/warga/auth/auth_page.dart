import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../core/widgets.dart';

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

  void _kirim() {
    final String? galat = _validasi();
    if (galat != null) {
      _tampilkan(galat);
      return;
    }
    // Backend Supabase belum ada, jadi akun belum benar-benar dibuat.
    _tampilkan(_daftar
        ? 'Pendaftaran belum terhubung ke server. Coba lagi setelah backend aktif.'
        : 'Masuk belum terhubung ke server. Coba lagi setelah backend aktif.');
    Navigator.of(context).pushReplacementNamed('/warga');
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
        child: SingleChildScrollView(
          child: Column(
            children: [
              const _HeaderAuth(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                  SaberSpacing.pageMargin,
                  SaberSpacing.xl,
                ),
                child: Column(
                  children: [
                    Text(
                      _daftar ? 'Daftar' : 'Selamat datang kembali',
                      style: SaberTypography.headlineLg.copyWith(color: SaberColors.primaryDark),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Text(
                      _daftar
                          ? 'Buat akun Saber baru untuk melapor'
                          : 'Masuk ke akun Saber kamu',
                      style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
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
                        label: 'Nama lengkap',
                        hint: 'Nama lengkap',
                        controller: _nama,
                      ),
                      const SizedBox(height: SaberSpacing.md),
                    ],
                    _FieldAuth(
                      ikon: Icons.mail,
                      label: 'Email',
                      hint: 'Masukkan email',
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: SaberSpacing.md),
                    _FieldAuth(
                      ikon: Icons.lock,
                      label: 'Kata sandi',
                      hint: 'Kata sandi',
                      controller: _sandi,
                      obscure: !_sandiTerlihat,
                      onToggleLihat: () => setState(() => _sandiTerlihat = !_sandiTerlihat),
                    ),
                    if (_daftar) ...[
                      const SizedBox(height: SaberSpacing.md),
                      _FieldAuth(
                        ikon: Icons.lock,
                        label: 'Konfirmasi kata sandi',
                        hint: 'Konfirmasi kata sandi',
                        controller: _konfirmasi,
                        obscure: !_konfirmasiTerlihat,
                        onToggleLihat: () =>
                            setState(() => _konfirmasiTerlihat = !_konfirmasiTerlihat),
                      ),
                    ] else
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              Navigator.of(context).pushNamed('/lupa-sandi'),
                          child: Text(
                            'Lupa kata sandi?',
                            style: SaberTypography.labelSm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: SaberColors.primaryDark,
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: SaberSpacing.lg),
                    SaberPrimaryButton(
                      label: _daftar ? 'Daftar' : 'Masuk',
                      onPressed: _kirim,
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
                          onPressed: () => _tampilkan('Kode undangan petugas belum terhubung.'),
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

/// Kepala halaman auth: logo Saber di atas latar hijau tua bergelombang.
class _HeaderAuth extends StatelessWidget {
  const _HeaderAuth();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          color: SaberColors.primaryDark,
          padding: const EdgeInsets.symmetric(vertical: SaberSpacing.xxl),
          child: Center(
            child: Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: SaberColors.surface,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.eco, size: 36, color: SaberColors.primary),
            ),
          ),
        ),
        const SaberWaveDivider(
          topColor: SaberColors.primaryDark,
          bottomColor: SaberColors.surface,
          amplitude: 20,
        ),
      ],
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

/// Field isian dengan ikon di kiri.
class _FieldAuth extends StatelessWidget {
  const _FieldAuth({
    required this.ikon,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
    this.onToggleLihat,
  });

  final IconData ikon;
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final VoidCallback? onToggleLihat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
        ),
        const SizedBox(height: SaberSpacing.sm),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SaberTypography.bodyMd.copyWith(color: SaberColors.textSecondary),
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
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}
