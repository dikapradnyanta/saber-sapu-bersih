import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/widgets.dart';

void main() {
  group('lebar gelombang', () {
    testWidgets('divider mengisi lebar layar, bukan nol', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SaberWaveDivider(
                  bottomColor: Color(0xFF2F7A2A),
                  wave: SaberWave.immutable,
                ),
              ],
            ),
          ),
        ),
      );

      final Size ukuran = tester.getSize(find.byType(SaberWaveDivider));
      expect(ukuran.width, 800);
      expect(ukuran.height, SaberWave.immutable.viewHeight);
    });

    testWidgets('tep Waves juga mengisi lebar', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                SaberWaveEdge(
                  color: Color(0xFFFFFFFF),
                  wave: SaberWave.tipis,
                ),
              ],
            ),
          ),
        ),
      );

      final Size ukuran = tester.getSize(find.byType(SaberWaveEdge));
      expect(ukuran.width, 800);
    });
  });
}
