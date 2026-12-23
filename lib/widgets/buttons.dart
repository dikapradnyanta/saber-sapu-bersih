import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Tombol utama SaBer: hijau, lebar penuh, radius pil.
class SaberPrimaryButton extends StatelessWidget {
  const SaberPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: SaberColors.primary,
          disabledBackgroundColor: SaberColors.disabled,
          shape: const StadiumBorder(),
          textStyle: SaberTypography.labelLg,
        ),
        child: icon == null
            ? Text(label)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20, color: SaberColors.onPrimary),
                  const SizedBox(width: SaberSpacing.sm),
                  Text(label, style: SaberTypography.labelLg.copyWith(color: SaberColors.onPrimary)),
                ],
              ),
      ),
    );
  }
}

/// Tombol bulat "lanjut": lingkaran putih dengan panah.
class SaberRoundArrowButton extends StatelessWidget {
  const SaberRoundArrowButton({super.key, required this.onPressed, this.background = SaberColors.surface, this.foreground = SaberColors.primaryDark});

  final VoidCallback onPressed;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Material(
        color: background,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Icon(Icons.arrow_forward, size: 22, color: foreground),
        ),
      ),
    );
  }
}
