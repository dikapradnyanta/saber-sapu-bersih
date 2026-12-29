import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/models.dart';
import 'package:saber/screens/warga/peringkat/peringkat_warga_page.dart';
import 'package:saber/screens/warga/peringkat/widgets/lembar_peringkat.dart';
import 'package:saber/services/fake/fake_saber_repository.dart';
import 'package:saber/services/repository_scope.dart';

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

  testWidgets('Baris posisi sendiri tidak duplikat saat sudah terlihat di list', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(halaman());
    await tester.pumpAndSettle();

    // warga-1 berada di posisi 4 dan langsung terlihat di daftar,
    // sehingga pin bawah memudar (opacity 0) dan tidak bisa di-tap.
    expect(find.text('4'), findsOneWidget);
    final AnimatedOpacity opacity = tester.widget<AnimatedOpacity>(
      find.byType(AnimatedOpacity),
    );
    expect(opacity.opacity, 0.0);

    final IgnorePointer ignore = tester.widget<IgnorePointer>(
      find.ancestor(
        of: find.byType(AnimatedSlide),
        matching: find.byType(IgnorePointer),
      ).first,
    );
    expect(ignore.ignoring, isTrue);
  });

  testWidgets(
    'Pin Posisi Kamu muncul saat peringkat pengguna di luar viewport dan memudar saat di-scroll terlihat',
    (WidgetTester tester) async {
      final List<Profile> daftar = List<Profile>.generate(
        25,
        (int i) => Profile(
          id: 'warga-$i',
          nama: 'Warga $i',
          role: UserRole.warga,
          poin: (25 - i) * 10,
          poinBulanan: (25 - i) * 10,
          poinMingguan: (25 - i) * 10,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: buildSaberTheme(),
          home: Scaffold(
            body: SizedBox(
              height: 400,
              child: LembarPeringkat(
                profil: daftar,
                idSaya: 'warga-19', // peringkat #20
                poin: (Profile p) => p.poin,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Awalnya #20 belum terlihat di list -> pin naik & tampil penuh.
      expect(find.text('#20'), findsOneWidget);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        1.0,
      );
      expect(
        tester.widget<AnimatedSlide>(find.byType(AnimatedSlide)).offset,
        Offset.zero,
      );

      // Scroll ke bawah sampai #20 terlihat di list -> pin turun & memudar.
      await tester.dragUntilVisible(
        find.textContaining('Warga 19'),
        find.byType(ListView),
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Warga 19'), findsOneWidget);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        0.0,
      );
      expect(
        tester.widget<AnimatedSlide>(find.byType(AnimatedSlide)).offset,
        const Offset(0, 0.35),
      );
      expect(
        tester
            .widget<IgnorePointer>(
              find.ancestor(
                of: find.byType(AnimatedSlide),
                matching: find.byType(IgnorePointer),
              ).first,
            )
            .ignoring,
        isTrue,
      );
    },
  );
}
