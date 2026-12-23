import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/screens/warga/riwayat/riwayat_laporan_page.dart';

void main() {
  Widget bungkus({required FakeSaberRepository repo, required Widget anak}) => SaberScope(
    repository: repo,
    child: MaterialApp(theme: buildSaberTheme(), home: anak),
  );

  testWidgets('Riwayat menampilkan keadaan kosong tanpa data', (WidgetTester tester) async {
    await tester.pumpWidget(
      bungkus(repo: FakeSaberRepository(), anak: const RiwayatLaporanPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada laporan'), findsOneWidget);
  });

  testWidgets('Riwayat menampilkan laporan yang ada', (WidgetTester tester) async {
    final FakeSaberRepository repo = FakeSaberRepository(demo: true);
    await repo.masuk(email: 'warga@saber.id', sandi: 'apapun');
    await tester.pumpWidget(
      bungkus(repo: repo, anak: const RiwayatLaporanPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Belum ada laporan'), findsNothing);
    expect(find.text('Jl. Tukad Yeh Aya'), findsWidgets);
  });
}
