import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';
import 'package:saber/services/ai/deteksi_foto_ai.dart';
import 'package:saber/domain/ai_saran.dart';

/// Kotak ambil foto. Susunan horizontal seperti desain Stitch.
class KotakFoto extends StatelessWidget {
  const KotakFoto({
    super.key,
    required this.foto,
    required this.saran,
    required this.onAmbil,
  });

  final XFile? foto;
  final SaranAi? saran;
  final VoidCallback onAmbil;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onAmbil,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(SaberSpacing.lg),
        decoration: BoxDecoration(
          color: SaberColors.surface,
          borderRadius: BorderRadius.circular(SaberRadius.lg),
          border: Border.all(color: SaberColors.border),
          boxShadow: const [
            BoxShadow(color: Color(0x0D1F2937), blurRadius: 14, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            SaberPhotoPlaceholder(size: 64),
            const SizedBox(width: SaberSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    foto == null ? 'Ambil atau pilih foto' : 'Ganti foto',
                    style: SaberTypography.titleMd.copyWith(
                      fontWeight: FontWeight.w600,
                      color: SaberColors.textPrimary,
                    ),
                  ),
                  Text(
                    saran == null
                        ? 'Pastikan tumpukan terlihat jelas'
                        : 'Saran AI: ${saran!.label} '
                            '(${verdictAiLabels[saran!.verdict]}, '
                            '${(saran!.skor * 100).round()}%)',
                    style: SaberTypography.labelSm.copyWith(
                      color: SaberColors.textVariant,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.photo_camera, size: 20, color: SaberColors.primaryDark),
          ],
        ),
      ),
    );
  }
}
