/// Kesimpulan deteksi foto laporan: apakah foto menunjuk ke sampah.
enum VerdictAi { ya, ragu, tidak }

/// Label kesimpulan yang disimpan di kolom `ai_label`.
const Map<VerdictAi, String> verdictAiLabels = {
  VerdictAi.ya: 'ya',
  VerdictAi.ragu: 'ragu',
  VerdictAi.tidak: 'tidak',
};

/// Kata kunci label ML Kit yang menunjuk ke sampah.
///
/// shortcut: daftar ini masih sementara. Kalibrasi ulang dengan 10-15 foto
/// sampel (sampah, bukan sampah, buram) sebelum dipakai di panel petugas.
const Set<String> kataSampah = {
  'trash',
  'garbage',
  'waste',
  'rubbish',
  'litter',
  'junk',
  'bottle',
  'plastic',
  'cardboard',
  'paper',
  'can',
  'bag',
  'tin',
  'wrapper',
  'package',
};

/// True kalau label ML Kit mengandung kata yang menunjuk ke sampah.
bool labelMenunjukSampah(String label) {
  final List<String> kata = label.toLowerCase().split(RegExp(r'\s+'));
  return kata.any(kataSampah.contains);
}

/// Kesimpulan dari daftar label ML Kit dan skor tertinggi.
///
/// Skor di bawah 0,7 membuat hasil "ragu" supaya petugas tetap memeriksa
/// laporan secara manual.
VerdictAi verdictDariLabel(List<String> labels, double skor) {
  if (labels.isEmpty) return VerdictAi.tidak;
  if (!labels.any(labelMenunjukSampah)) return VerdictAi.tidak;
  return skor >= 0.7 ? VerdictAi.ya : VerdictAi.ragu;
}
