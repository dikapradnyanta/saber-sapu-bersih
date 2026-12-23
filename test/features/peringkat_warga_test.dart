import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/services/repository_scope.dart';
import 'package:saber/screens/warga/peringkat/peringkat_warga_page.dart';

void main() {
  Widget halaman() => SaberScope(
        repository: FakeSaberRepository(demo: true),
        child: MaterialApp(
          theme: buildSaberTheme(),
          home: const PeringkatWargaPage(currentUserId: 'warga-1'),
        ),
      );

  testWidgets('Peringkat menampilkan panggung tiga teratas', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(halaman());
    await tester.pump();

    expect(find.text('Peringkat Warga'), findsOneWidget);
    expect(find.text('Mingguan'), findsOneWidget);
    expect(find.text('Bulanan'), findsOneWidget);
    expect(find.text('Semua'), findsOneWidget);

    // Tiga teratas tampil di panggung, jadi lencana TOP 1 sampai TOP 3 ada.
    expect(find.text('TOP 1'), findsOneWidget);
    expect(find.text('TOP 2'), findsOneWidget);
    expect(find.text('TOP 3'), findsOneWidget);
    expect(find.text('Peringkat Lainnya'), findsOneWidget);
  });

  testWidgets('Baris posisi sendiri tampil di papan peringkat', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(halaman());
    await tester.pump();

    expect(find.text('Posisi Kamu'), findsOneWidget);
    expect(find.text('#4'), findsOneWidget);
    expect(find.text('30 poin lagi ke 3 besar'), findsOneWidget);
  });
}
