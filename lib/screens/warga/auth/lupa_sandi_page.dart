import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Layar atur ulang kata sandi lewat kode OTP.
class LupaSandiPage extends StatefulWidget {
  const LupaSandiPage({super.key});

  @override
  State<LupaSandiPage> createState() => _LupaSandiPageState();
}

class _LupaSandiPageState extends State<LupaSandiPage> {
  final TextEditingController _email = TextEditingController();
  final List<TextEditingController> _otp =
      List.generate(6, (_) => TextEditingController());

  @override
  void dispose() {
    _email.dispose();
    for (final TextEditingController c in _otp) {
      c.dispose();
    }
    super.dispose();
  }

  void _kirim() {
    if (_email.text.trim().isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('Email atau nomor HP wajib diisi')));
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Kirim OTP belum terhubung ke server. Coba lagi setelah backend aktif.'),
      ));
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
                    child: SaberHeaderBackground(scrim: 0.65),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: SaberWaveEdge(
                      color: SaberColors.surface,
                      wave: SaberWave.tipisMiring,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      SaberSpacing.md,
                      SaberSpacing.md,
                      SaberSpacing.pageMargin,
                      SaberSpacing.xxl,
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          style: IconButton.styleFrom(
                            backgroundColor: SaberColors.surface.withValues(alpha: 0.15),
                            foregroundColor: SaberColors.onPrimary,
                          ),
                          icon: const Icon(Icons.chevron_left, size: 20),
                        ),
                        const SizedBox(width: SaberSpacing.md),
                        Text(
                          'Atur Ulang Sandi',
                          style: SaberTypography.headlineLg.copyWith(color: SaberColors.onPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(SaberSpacing.pageMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lupa kata sandi?',
                      style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Text(
                      'Masukkan email atau nomor HP terdaftar. Kami akan mengirimkan kode OTP 6 digit untuk verifikasi.',
                      style: SaberTypography.bodyMd.copyWith(color: SaberColors.textVariant),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    Text(
                      'Email atau Nomor HP',
                      style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: 'nama@email.com atau 0812...',
                        hintStyle:
                            SaberTypography.bodyMd.copyWith(color: SaberColors.textSecondary),
                        filled: true,
                        fillColor: SaberColors.surfaceContainer,
                      ),
                    ),
                    const SizedBox(height: SaberSpacing.xl),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Kode Verifikasi OTP',
                          style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
                        ),
                        TextButton(
                          onPressed: null,
                          child: Text(
                            'Kirim ulang (00:45)',
                            style: SaberTypography.labelSm.copyWith(
                              color: SaberColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: SaberSpacing.sm),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(6, (int i) {
                        return SizedBox(
                          width: 46,
                          height: 56,
                          child: TextField(
                            controller: _otp[i],
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            keyboardType: TextInputType.number,
                            style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
                            decoration: const InputDecoration(
                              counterText: '',
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        );
                      }),
                    ),
                    const Spacer(),
                    SaberPrimaryButton(label: 'Verifikasi kode OTP', onPressed: _kirim),
                    const SizedBox(height: SaberSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Ingat kata sandi?',
                          style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Masuk sekarang',
                            style: SaberTypography.labelSm.copyWith(
                              fontWeight: FontWeight.w600,
                              color: SaberColors.primaryDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
