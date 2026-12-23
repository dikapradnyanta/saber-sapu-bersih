import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';

import 'package:saber/domain/ai_saran.dart';

/// Hasil deteksi foto di HP.
class SaranAi {
  const SaranAi({
    required this.verdict,
    required this.label,
    required this.skor,
  });

  /// Kesimpulan ya, ragu, atau tidak.
  final VerdictAi verdict;

  /// Label ML Kit dengan skor tertinggi.
  final String label;

  /// Skor keyakinan label tertinggi, 0 sampai 1.
  final double skor;
}

/// Deteksi foto di HP dengan ML Kit.
///
/// Kode ini hanya berjalan di Android dan iOS. Kalau ML Kit gagal atau tidak
/// mengembalikan label, hasilnya null supaya laporan tetap diproses manual.
Future<SaranAi?> deteksiFoto(String path) async {
  try {
    final ImageLabeler labeler = ImageLabeler(
      options: ImageLabelerOptions(confidenceThreshold: 0.5),
    );
    final List<ImageLabel> labels = await labeler.processImage(
      InputImage.fromFilePath(path),
    );
    await labeler.close();

    if (labels.isEmpty) return null;

    labels.sort((ImageLabel a, ImageLabel b) => b.confidence.compareTo(a.confidence));
    final ImageLabel teratas = labels.first;
    return SaranAi(
      verdict: verdictDariLabel(
        labels.map((ImageLabel l) => l.label).toList(),
        teratas.confidence,
      ),
      label: teratas.label,
      skor: teratas.confidence,
    );
  } catch (_) {
    return null;
  }
}
