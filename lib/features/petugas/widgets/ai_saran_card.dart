import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../domain/ai_saran.dart';

/// Komponen penampil Saran AI pada Detail Laporan Petugas (T39).
/// Hanya bersifat informatif/saran, tidak mengubah status atau poin secara otomatis.
class AiSaranCard extends StatelessWidget {
  const AiSaranCard({
    super.key,
    required this.aiLabel,
    required this.aiSkor,
  });

  final String? aiLabel;
  final double? aiSkor;

  @override
  Widget build(BuildContext context) {
    final AiSaranStatus? saran = hitungSaranAi(aiLabel: aiLabel, aiSkor: aiSkor);

    if (saran == null || aiLabel == null) {
      return Container(
        padding: const EdgeInsets.all(SaberSpacing.md),
        decoration: BoxDecoration(
          color: SaberColors.surfaceMuted,
          borderRadius: BorderRadius.circular(SaberRadius.md),
          border: Border.all(color: SaberColors.border),
        ),
        child: Row(
          children: const [
            Icon(Icons.smart_toy_outlined, color: SaberColors.textSecondary),
            SizedBox(width: SaberSpacing.md),
            Text(
              'Tidak ada saran AI',
              style: TextStyle(color: SaberColors.textSecondary, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      );
    }

    Color badgeColor;
    IconData badgeIcon;
    switch (saran) {
      case AiSaranStatus.ya:
        badgeColor = Colors.green;
        badgeIcon = Icons.check_circle_outline;
        break;
      case AiSaranStatus.ragu:
        badgeColor = Colors.orange;
        badgeIcon = Icons.help_outline;
        break;
      case AiSaranStatus.tidak:
        badgeColor = Colors.red;
        badgeIcon = Icons.highlight_off;
        break;
    }

    final int skorPersen = ((aiSkor ?? 0) * 100).round();

    return Container(
      padding: const EdgeInsets.all(SaberSpacing.md),
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: badgeColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(badgeIcon, color: badgeColor, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Saran Analisis AI',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$skorPersen%',
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Label: $aiLabel • Saran: ${formatSaranAiLabel(saran)}',
            style: const TextStyle(fontSize: 13, color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Catatan: Keputusan verifikasi tetap di tangan petugas.',
            style: TextStyle(fontSize: 11, color: SaberColors.textSecondary, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }
}
