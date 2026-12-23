import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';

/// Grafik batang mingguan sederhana.
class AdminBarChart extends StatelessWidget {
  const AdminBarChart({
    super.key,
    required this.nilai,
    required this.label,
    this.warna = SaberColors.primary,
  });

  /// Jumlah laporan per hari, 7 hari terakhir.
  final List<int> nilai;

  /// Label hari di bawah batang.
  final List<String> label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    final int tertinggi = nilai.fold<int>(1, (int a, int b) => b > a ? b : a);
    return SizedBox(
      height: 156,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < nilai.length; i++)
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${nilai[i]}',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 12 + (96 * nilai[i] / tertinggi),
                    decoration: BoxDecoration(
                      color: warna,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label[i],
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
