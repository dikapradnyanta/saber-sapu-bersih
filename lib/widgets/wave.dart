import 'package:flutter/material.dart';

/// Bentuk gelombang yang dipakai di desain Stitch.
///
/// Path-nya diambil apa adanya dari SVG Stitch supaya lekukan gelombang di
/// aplikasi sama persis dengan desain, bukan digambar ulang.
enum SaberWave {
  /// Gelombang penuh: hijaumeet di bawah, dipakai onboarding 1 dan 3.
  immutable('M0 32C85 4 135 72 215 44C285 20 335 66 390 36V80H0V32Z'),

  /// Gelombang terbalik: warna atas turun ke bawah, dipakai onboarding 2.
  turun('M0 0H390V28C335 58 280 -2 215 32C140 72 75 4 0 36V0Z'),

  /// Gelombang naik lembut, dipakai tepi bawah header auth.
  naikHalus('M0 18C120 0 260 18 390 42V64H0V18Z'),

  /// Gelombang turun lembut, dipakai tepi bawah header daftar.
  turunHalus('M0 42C120 62 260 44 390 22V64H0V42Z'),

  /// Gelombang tipis, dipakai tepi bawah header pilih peran.
  tipis('M0 34C115 58 255 44 390 18V64H0V34Z'),

  /// Gelombang tipis miring, dipakai tepi bawah header lupa sandi.
  tipisMiring('M0 28C115 52 255 38 390 14V56H0V28Z'),

  /// Gelombang rendah, dipakai tepi bawah layar laporan terkirim.
  rendah('M0 24C95 4 215 42 390 14L390 42L0 42Z');

  const SaberWave(this.path);

  /// Path SVG dalam viewBox 390 x tinggiWave.
  final String path;

  /// Tinggi viewBox untuk gelombang ini.
  double get viewHeight => switch (this) {
        SaberWave.immutable || SaberWave.turun => 80,
        SaberWave.rendah => 42,
        SaberWave.tipisMiring => 56,
        _ => 64,
      };
}

/// Ubah path SVG Stitch (perintah M, C, V, H, L, Z) jadi [Path] Flutter.
///
/// Path Stitch ditulis rapat, misalnya `M0 32C85 4`, jadi tokenizing memakai
/// regex yang memisahkan perintah dari angkanya.
Path parseSaberWavePath(String d) {
  final Path path = Path();
  final List<String> token = RegExp(
    r'[A-Za-z]|-?\d*\.?\d+',
  ).allMatches(d.replaceAll(',', ' ')).map((RegExpMatch m) => m[0]!).toList();

  double cx = 0;
  double cy = 0;
  int i = 0;
  while (i < token.length) {
    final String cmd = token[i++];
    switch (cmd) {
      case 'M':
        cx = double.parse(token[i++]);
        cy = double.parse(token[i++]);
        path.moveTo(cx, cy);
      case 'C':
        final double x1 = double.parse(token[i++]);
        final double y1 = double.parse(token[i++]);
        final double x2 = double.parse(token[i++]);
        final double y2 = double.parse(token[i++]);
        final double x = double.parse(token[i++]);
        final double y = double.parse(token[i++]);
        path.cubicTo(x1, y1, x2, y2, x, y);
        cx = x;
        cy = y;
      case 'V':
        cy = double.parse(token[i++]);
        path.lineTo(cx, cy);
      case 'H':
        cx = double.parse(token[i++]);
        path.lineTo(cx, cy);
      case 'L':
        cx = double.parse(token[i++]);
        cy = double.parse(token[i++]);
        path.lineTo(cx, cy);
      case 'Z':
        path.close();
    }
  }
  return path;
}
