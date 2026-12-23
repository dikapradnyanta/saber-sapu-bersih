import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Field formulir bertumpuk dengan label kecil di atas.
class FieldForm extends StatelessWidget {
  const FieldForm({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.maxLines = 1,
    this.keyboardType,
  });

  final String label;
  final String hint;
  final TextEditingController controller;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: SaberTypography.labelSm.copyWith(
            fontWeight: FontWeight.w600,
            color: SaberColors.textVariant,
          ),
        ),
        const SizedBox(height: SaberSpacing.sm),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: SaberTypography.bodyMd.copyWith(color: SaberColors.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SaberTypography.bodyMd.copyWith(
              color: SaberColors.textSecondary,
            ),
            filled: true,
            fillColor: SaberColors.surfaceContainer,
          ),
        ),
      ],
    );
  }
}
