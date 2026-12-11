import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/widgets.dart';

void main() {
  group('gelombang Stitch', () {
    // Path Stitch untuk gelombang onboarding 1, ditulis rapat tanpa spasi
    // di antara perintah dan angka.
    const String d = 'M0 32C85 4 135 72 215 44C285 20 335 66 390 36V80H0V32Z';

    test('path menghasilkan kurva, bukan garis lurus', () {
      final Path path = parseSaberWavePath(d);

      final List<PathMetric> metrics = path.computeMetrics().toList();
      expect(metrics, hasLength(1));

      // Garis lurus dari (0,32) ke (390,36) panjangnya sekitar 390.
      // Gelombang asli punya lekukan, jadi panjangnya lebih dari itu.
      expect(metrics.first.length, greaterThan(400));
    });

    test('titik awal path benar', () {
      final Path path = parseSaberWavePath(d);

      final PathMetric metric = path.computeMetrics().first;
      final Tangent? awal = metric.getTangentForOffset(0);
      expect(awal, isNotNull);
      expect(awal!.position.dx, closeTo(0, 0.01));
      expect(awal.position.dy, closeTo(32, 0.01));
    });

    test('path tiap gelombang Stitch bisa diurai', () {
      for (final SaberWave wave in SaberWave.values) {
        final Path path = parseSaberWavePath(wave.path);
        expect(
          path.computeMetrics(),
          isNotEmpty,
          reason: 'path ${wave.name} gagal diurai',
        );
      }
    });
  });
}
