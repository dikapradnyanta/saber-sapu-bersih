import 'package:flutter_test/flutter_test.dart';
import 'package:saber/main.dart';

void main() {
  testWidgets('Menampilkan nama aplikasi', (WidgetTester tester) async {
    await tester.pumpWidget(const SaberApp());

    expect(find.text('Saber - Sapu Bersih Sampah Liar'), findsOneWidget);
  });
}
