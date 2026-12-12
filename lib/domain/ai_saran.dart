/// Kategori saran AI untuk laporan sampah liar (T39).
enum AiSaranStatus {
  ya,
  ragu,
  tidak,
}

/// Menghitung saran AI berdasarkan label dan skor (skor rentang 0.0 sampai 1.0).
/// - Skor >= 0.7: Ya (Valid / Sampah Liar)
/// - Skor 0.4 - 0.69: Ragu (Perlu ditinjau manual)
/// - Skor < 0.4: Tidak (Bukan sampah liar / tidak valid)
AiSaranStatus? hitungSaranAi({
  required String? aiLabel,
  required double? aiSkor,
}) {
  if (aiLabel == null || aiLabel.trim().isEmpty || aiSkor == null) {
    return null;
  }

  if (aiSkor >= 0.7) {
    return AiSaranStatus.ya;
  } else if (aiSkor >= 0.4) {
    return AiSaranStatus.ragu;
  } else {
    return AiSaranStatus.tidak;
  }
}

/// Label teks untuk saran AI.
String formatSaranAiLabel(AiSaranStatus status) {
  switch (status) {
    case AiSaranStatus.ya:
      return 'Ya (Sesuai Sampah Liar)';
    case AiSaranStatus.ragu:
      return 'Ragu (Perlu Verifikasi Manual)';
    case AiSaranStatus.tidak:
      return 'Tidak (Kurang Valid)';
  }
}
