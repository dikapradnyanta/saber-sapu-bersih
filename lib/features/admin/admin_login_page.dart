import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/app_router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/repositories.dart';
import '../../data/repository_scope.dart';

/// Layar masuk khusus panel admin web.
///
/// Sesuai desain Stitch "Login Web Admin": panel brand di kiri, form di kanan.
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _sandi = TextEditingController();

  bool _sandiTerlihat = false;
  bool _ingat = true;
  bool _mengirim = false;
  String? _galat;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    final String email = _email.text.trim();
    if (email.isEmpty || _sandi.text.isEmpty) {
      setState(() => _galat = 'Email dan kata sandi wajib diisi');
      return;
    }
    setState(() {
      _mengirim = true;
      _galat = null;
    });
    try {
      final Profile profil =
          await SaberScope.of(context).masuk(email: email, sandi: _sandi.text);
      if (!mounted) return;
      if (profil.role != UserRole.admin) {
        await SaberScope.of(context).keluar();
        if (!mounted) return;
        setState(() {
          _galat = 'Akun ini bukan admin. Masuk lewat aplikasi Saber.';
          _mengirim = false;
        });
        return;
      }
      Navigator.of(context).pushReplacementNamed(SaberRoutes.admin);
    } on AuthException catch (e) {
      if (mounted) setState(() => _galat = e.pesan);
    } catch (_) {
      if (mounted) setState(() => _galat = 'Gagal masuk. Coba lagi.');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SaberColors.surface,
      body: Row(
        children: [
          const Expanded(flex: 5, child: _PanelBrand()),
          Expanded(flex: 4, child: _PanelForm(
            email: _email,
            sandi: _sandi,
            sandiTerlihat: _sandiTerlihat,
            ingat: _ingat,
            galat: _galat,
            mengirim: _mengirim,
            onToggleSandi: () =>
                setState(() => _sandiTerlihat = !_sandiTerlihat),
            onIngat: (bool v) => setState(() => _ingat = v),
            onMasuk: _masuk,
          )),
        ],
      ),
    );
  }
}

/// Panel hijau kiri: logo Saber Admin, pernyataan utama, dan catatan akses.
class _PanelBrand extends StatelessWidget {
  const _PanelBrand();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: SaberColors.primaryDark,
      padding: const EdgeInsets.all(SaberSpacing.xxl),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.12,
              child: SvgPicture.asset(
                'assets/img/saber_splash_botanical.svg',
                fit: BoxFit.cover,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: SaberColors.onPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.cleaning_services,
                      color: SaberColors.onPrimary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: SaberSpacing.md),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Saber Admin',
                        style: SaberTypography.titleLg.copyWith(
                          color: SaberColors.onPrimary,
                        ),
                      ),
                      Text(
                        'Sapu Bersih Sampah Liar',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.onPrimary.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: SaberSpacing.xxl),
              Text(
                'Panel Kendali Kebersihan Wilayah',
                style: SaberTypography.displayLg.copyWith(
                  color: SaberColors.onPrimary,
                ),
              ),
              const SizedBox(height: SaberSpacing.md),
              SizedBox(
                width: 420,
                child: Text(
                  'Pantau laporan warga, verifikasi pengajuan petugas lapangan, '
                  'dan kelola kode undangan dalam satu dashboard terpadu.',
                  style: SaberTypography.bodyMd.copyWith(
                    color: SaberColors.onPrimary.withValues(alpha: 0.85),
                  ),
                ),
              ),
              const SizedBox(height: SaberSpacing.xxl),
              Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 18,
                    color: SaberColors.onPrimary,
                  ),
                  const SizedBox(width: SaberSpacing.sm),
                  Text(
                    'Akses khusus operator DLHK & admin terdaftar',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Form masuk di kanan.
class _PanelForm extends StatelessWidget {
  const _PanelForm({
    required this.email,
    required this.sandi,
    required this.sandiTerlihat,
    required this.ingat,
    required this.galat,
    required this.mengirim,
    required this.onToggleSandi,
    required this.onIngat,
    required this.onMasuk,
  });

  final TextEditingController email;
  final TextEditingController sandi;
  final bool sandiTerlihat;
  final bool ingat;
  final String? galat;
  final bool mengirim;
  final VoidCallback onToggleSandi;
  final ValueChanged<bool> onIngat;
  final VoidCallback onMasuk;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(SaberSpacing.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Masuk ke Dashboard Admin',
                style: SaberTypography.headlineLg.copyWith(
                  color: SaberColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Gunakan akun admin yang terdaftar di sistem Saber.',
                style: SaberTypography.bodyMd.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
              const SizedBox(height: SaberSpacing.xl),
              Text(
                'Email Admin',
                style: SaberTypography.labelLg.copyWith(
                  color: SaberColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  hintText: 'admin@saber.id',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
              ),
              const SizedBox(height: SaberSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Kata Sandi',
                      style: SaberTypography.labelLg.copyWith(
                        color: SaberColors.textPrimary,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context)
                        .pushNamed(SaberRoutes.lupaSandi),
                    child: const Text('Lupa kata sandi?'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TextField(
                controller: sandi,
                obscureText: !sandiTerlihat,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    onPressed: onToggleSandi,
                    icon: Icon(
                      sandiTerlihat
                      ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: SaberSpacing.md),
              Row(
                children: [
                  Checkbox(
                    value: ingat,
                    onChanged: (bool? v) => onIngat(v ?? false),
                  ),
                  Text(
                    'Ingat saya di perangkat ini',
                    style: SaberTypography.bodyMd.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
              if (galat != null) ...[
                const SizedBox(height: SaberSpacing.sm),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(SaberSpacing.md),
                  decoration: BoxDecoration(
                    color: SaberColors.statusTerlambat.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(SaberRadius.sm),
                  ),
                  child: Text(
                    galat!,
                    style: SaberTypography.bodyMd.copyWith(
                      color: SaberColors.statusTerlambat,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: SaberSpacing.lg),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: mengirim ? null : onMasuk,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: SaberColors.primary,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(mengirim ? 'Memproses...' : 'Masuk'),
                ),
              ),
              const SizedBox(height: SaberSpacing.lg),
              Text(
                'Butuh akun admin? Hubungi operator DLHK atau admin Saber.',
                style: SaberTypography.labelSm.copyWith(
                  color: SaberColors.textVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
