import 'package:flutter/material.dart';

import 'package:saber/core/app_router.dart';
import 'package:saber/core/theme.dart';

/// Form masuk di kanan.
class LoginPanelForm extends StatelessWidget {
  const LoginPanelForm({
    super.key,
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
                'Gunakan akun admin yang terdaftar di sistem SaBer.',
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
                'Butuh akun admin? Hubungi operator DLHK atau admin SaBer.',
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
