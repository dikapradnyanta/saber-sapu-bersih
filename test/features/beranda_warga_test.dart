import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/screens/warga/beranda/beranda_warga_page.dart';

void main() {
  testWidgets('Beranda menampilkan fallback saat lokasi tidak terdeteksi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SaberScope(
        repository: FakeSaberRepository(),
        child: MaterialApp(
          theme: buildSaberTheme(),
          home: const BerandaWargaPage(),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Lokasi belum terdeteksi'), findsOneWidget);
    expect(
      find.text('Izinkan akses lokasi untuk melihat alamat'),
      findsOneWidget,
    );
  });

  testWidgets('Tile Lapor di beranda membuka form laporan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      SaberScope(
        repository: FakeSaberRepository(),
        child: MaterialApp(
          theme: buildSaberTheme(),
          home: const BerandaWargaPage(),
          routes: <String, WidgetBuilder>{
            '/form-laporan': (_) => const Scaffold(body: Text('Form Laporan')),
          },
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Lapor'));
    await tester.pumpAndSettle();

    expect(find.text('Form Laporan'), findsOneWidget);
  });

  testWidgets('Tile Poin Saya membuka tab profil', (WidgetTester tester) async {
    int tabTerbuka = -1;

    await tester.pumpWidget(
      SaberScope(
        repository: FakeSaberRepository(),
        child: MaterialApp(
          theme: buildSaberTheme(),
          home: BerandaWargaPage(onBukaTab: (int i) => tabTerbuka = i),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Poin Saya'));
    await tester.pump();

    expect(tabTerbuka, 3);
  });
}
