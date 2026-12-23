import 'package:flutter_test/flutter_test.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/main.dart';

void main() {
  testWidgets('Menampilkan nama aplikasi', (WidgetTester tester) async {
    await tester.pumpWidget(
      SaberApp(repository: FakeSaberRepository()),
    );
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('SaBer'), findsOneWidget);
    expect(find.text('Sapu Bersih Sampah Liar'), findsOneWidget);
  });
}
