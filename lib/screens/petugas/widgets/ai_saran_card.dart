import 'package:flutter/material.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/domain/ai_saran.dart';

/// Komponen penampil saran AI pada detail laporan petugas (T39).
///
/// Hanya informatif: status dan poin tetap ditentukan aturan pasti.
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
    final VerdictAi? saran = (aiLabel == null || aiSkor == null)
        ? null
        : verdictDariLabel([aiLabel!], aiSkor!);

    if (saran == null) {
      return Container(
        padding: const EdgeInsets.all(SaberSpacing.md),
        decoration: BoxDecoration(
          color: SaberColors.surfaceContainer,
          borderRadius: BorderRadius.circular(SaberRadius.md),
          border: Border.all(color: SaberColors.border),
        ),
        child: const Row(
          children: [
            Icon(Icons.smart_toy_outlined, color: SaberColors.textSecondary),
            SizedBox(width: SaberSpacing.md),
            Text(
              'Tidak ada saran AI',
              style: TextStyle(
                color: SaberColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      );
    }

    final Color warnaBadge = switch (saran) {
      VerdictAi.ya => SaberColors.statusSelesai,
      VerdictAi.ragu => SaberColors.statusDiangkut,
      VerdictAi.tidak => SaberColors.textSecondary,
    };
    final IconData ikonBadge = switch (saran) {
      VerdictAi.ya => Icons.check_circle_outline,
      VerdictAi.ragu => Icons.help_outline,
      VerdictAi.tidak => Icons.highlight_off,
    };

    final int skorPersen = ((aiSkor ?? 0) * 100).round();

    return Container(
      padding: const EdgeInsets.all(SaberSpacing.md),
      decoration: BoxDecoration(
        color: warnaBadge.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(SaberRadius.md),
        border: Border.all(color: warnaBadge.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikonBadge, color: warnaBadge, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Saran Analisis AI',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: warnaBadge,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '$skorPersen%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Label: $aiLabel • Saran: ${verdictAiLabels[saran]}',
            style: const TextStyle(fontSize: 13, color: SaberColors.textPrimary),
          ),
          const SizedBox(height: 4),
          const Text(
            'Catatan: keputusan verifikasi tetap di tangan petugas.',
            style: TextStyle(
              fontSize: 11,
              color: SaberColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}
