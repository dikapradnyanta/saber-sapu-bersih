import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Baris pencarian di atas peta.
class BarisCari extends StatelessWidget {
  const BarisCari({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: SaberSpacing.lg),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x141F2937), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 20, color: SaberColors.textVariant),
          const SizedBox(width: SaberSpacing.sm),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: SaberTypography.bodyMd.copyWith(
                color: SaberColors.textPrimary,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'Cari alamat atau nama jalan',
                hintStyle: SaberTypography.bodyMd.copyWith(
                  color: SaberColors.textSecondary,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: onClear,
            icon: const Icon(
              Icons.close,
              size: 18,
              color: SaberColors.textVariant,
            ),
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
