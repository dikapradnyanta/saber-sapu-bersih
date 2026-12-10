import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/features/warga/onboarding/onboarding_page.dart';

void main() {
  /// Setara ukuran layar desain di Stitch (390 x 884).
  void setUkuranLayar(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 884);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget bungkus(Widget anak) => MaterialApp(
    theme: buildSaberTheme(),
    home: anak,
  );

  testWidgets('Onboarding menampilkan judul halaman pertama', (WidgetTester tester) async {
    setUkuranLayar(tester);
    await tester.pumpWidget(bungkus(const OnboardingPage()));

    expect(find.text('Laporkan sampah liar dalam hitungan detik'), findsOneWidget);
    expect(find.text('Lewati'), findsOneWidget);
  });

  testWidgets('Tombol lanjut pindah ke halaman kedua', (WidgetTester tester) async {
    setUkuranLayar(tester);
    await tester.pumpWidget(bungkus(const OnboardingPage()));

    await tester.tap(find.byIcon(Icons.arrow_forward));
    await tester.pumpAndSettle();

    expect(find.text('Pantau status hingga tuntas diangkut'), findsOneWidget);
  });
}
