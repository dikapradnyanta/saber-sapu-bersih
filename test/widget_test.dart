import 'package:flutter_test/flutter_test.dart';
import 'package:saber/main.dart';

void main() {
  testWidgets('Menampilkan nama aplikasi', (WidgetTester tester) async {
    await tester.pumpWidget(const SaberApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('Saber'), findsOneWidget);
    expect(find.text('Sapu Bersih Sampah Liar'), findsOneWidget);
  });
}
