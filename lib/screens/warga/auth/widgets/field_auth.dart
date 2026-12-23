import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Field isian dengan ikon di kiri, tinggi 48, radius kecil.
class FieldAuth extends StatelessWidget {
  const FieldAuth({
    super.key,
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
