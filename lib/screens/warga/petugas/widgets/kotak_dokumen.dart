import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'package:saber/core/theme.dart';
import 'package:saber/widgets.dart';

/// Kotak unggah surat tugas atau kartu identitas.
class KotakDokumen extends StatelessWidget {
  const KotakDokumen({super.key, required this.dokumen, required this.onAmbil});

  final XFile? dokumen;
  final VoidCallback onAmbil;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Surat Tugas / KTP',
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.textVariant,
              ),
            ),
            Text(
              'Wajib',
              style: SaberTypography.labelSm.copyWith(
                fontWeight: FontWeight.w600,
                color: SaberColors.secondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: SaberSpacing.sm),
        GestureDetector(
          onTap: onAmbil,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(SaberSpacing.lg),
            decoration: BoxDecoration(
              color: SaberColors.surface,
              borderRadius: BorderRadius.circular(SaberRadius.lg),
              border: Border.all(color: SaberColors.border),
            ),
            child: Row(
              children: [
                const SaberPhotoPlaceholder(
                  size: 56,
                  assetPath: 'assets/img/saber_svc_report.svg',
                ),
                const SizedBox(width: SaberSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dokumen == null ? 'Unggah foto dokumen' : 'Ganti dokumen',
                        style: SaberTypography.titleMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: SaberColors.textPrimary,
                        ),
                      ),
                      Text(
                        'JPG atau PNG, maks. 5 MB',
                        style: SaberTypography.labelSm.copyWith(
                          color: SaberColors.textVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.upload_file,
                  size: 20,
                  color: SaberColors.primaryDark,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
