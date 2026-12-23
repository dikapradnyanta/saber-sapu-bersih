import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/services/lokasi.dart';

/// Daftar hasil pencarian alamat.
class DaftarHasil extends StatelessWidget {
  const DaftarHasil({super.key, required this.hasil, required this.onPilih});

  final List<HasilAlamat> hasil;
  final ValueChanged<HasilAlamat> onPilih;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 240),
      decoration: BoxDecoration(
        color: SaberColors.surface,
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: SaberColors.border),
        boxShadow: const [
          BoxShadow(color: Color(0x141F2937), blurRadius: 18, offset: Offset(0, 6)),
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: hasil.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (BuildContext context, int i) {
          final HasilAlamat h = hasil[i];
          return ListTile(
            dense: true,
            leading: const Icon(
              Icons.place_outlined,
              size: 20,
              color: SaberColors.primaryDark,
            ),
            title: Text(
              h.label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SaberTypography.bodyMd.copyWith(
                color: SaberColors.textPrimary,
              ),
            ),
            onTap: () => onPilih(h),
          );
        },
      ),
    );
  }
}
