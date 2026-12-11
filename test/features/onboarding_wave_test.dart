import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/widgets.dart';
import 'package:saber/features/warga/onboarding/onboarding_page.dart';

void main() {
  testWidgets('halaman onboarding memuat gelombang', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2280);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: OnboardingPage()));

    expect(find.byType(SaberWaveDivider), findsWidgets);

    final Size ukuran = tester.getSize(find.byType(SaberWaveDivider).first);
    expect(ukuran.width, greaterThan(0));
    expect(ukuran.height, greaterThan(0));
  });
}
