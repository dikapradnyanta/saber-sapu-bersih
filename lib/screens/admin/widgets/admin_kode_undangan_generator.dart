import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/screens/admin/admin_stats.dart';
import 'admin_card.dart';

/// Panel generator kode undangan.
class KodeUndanganGenerator extends StatelessWidget {
  const KodeUndanganGenerator({
    super.key,
    required this.wilayah,
    required this.kuota,
    required this.masaHari,
    required this.onWilayah,
    required this.onKuota,
    required this.onMasa,
  });

  final String wilayah;
  final int kuota;
  final int masaHari;
  final ValueChanged<String> onWilayah;
  final ValueChanged<int> onKuota;
  final ValueChanged<int> onMasa;

  @override
  Widget build(BuildContext context) {
    return AdminCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Generator Kode',
            style: SaberTypography.titleLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: SaberSpacing.lg),
          Text(
            'Wilayah Penugasan',
            style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: wilayah,
            isExpanded: true,
            items: boroughDenpasar
                .map((String b) => DropdownMenuItem<String>(value: b, child: Text(b)))
                .toList(),
            onChanged: (String? v) {
              if (v != null) onWilayah(v);
            },
          ),
          const SizedBox(height: SaberSpacing.lg),
          Text(
            'Kuota Penggunaan',
            style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: SaberSpacing.sm,
            children: [
              for (final int q in [1, 5, 10, 25])
                ChoiceChip(
                  label: Text('$q'),
                  selected: kuota == q,
                  onSelected: (_) => onKuota(q),
                ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          Text(
            'Masa Berlaku',
            style: SaberTypography.labelLg.copyWith(color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: SaberSpacing.sm,
            children: [
              for (final int h in [7, 30])
                ChoiceChip(
                  label: Text('$h Hari'),
                  selected: masaHari == h,
                  onSelected: (_) => onMasa(h),
                ),
            ],
          ),
          const SizedBox(height: SaberSpacing.lg),
          Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: SaberColors.textVariant),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Akun warga yang memasukkan kode ini akan langsung aktif sebagai '
                  'petugas sesuai kuota dan masa berlaku kode.',
                  style: SaberTypography.labelSm.copyWith(color: SaberColors.textVariant),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
