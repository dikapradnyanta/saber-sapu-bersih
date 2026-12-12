import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/theme.dart';
import 'package:saber/domain/report_status.dart';
import 'package:saber/features/petugas/widgets/terlambat_badge.dart';

void main() {
  Widget bungkus(Widget anak) =>
      MaterialApp(theme: buildSaberTheme(), home: Scaffold(body: anak));

  final DateTime now = DateTime.utc(2026, 12, 12, 12, 0);

  testWidgets('Menampilkan badge Terlambat saat tepat 48 jam', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      bungkus(
        SaberTerlambatBadge(
          dibuatPada: now.subtract(const Duration(hours: 48)),
          status: ReportStatus.dilaporkan,
          sekarang: () => now,
        ),
      ),
    );

    expect(find.text('Terlambat'), findsOneWidget);
  });

  testWidgets('Tidak menampilkan badge pada 47 jam 59 menit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      bungkus(
        SaberTerlambatBadge(
          dibuatPada: now.subtract(const Duration(hours: 47, minutes: 59)),
          status: ReportStatus.dilaporkan,
          sekarang: () => now,
        ),
      ),
    );

    expect(find.text('Terlambat'), findsNothing);
  });

  testWidgets('Tidak menampilkan badge untuk laporan Ditolak meski lewat 48 jam', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      bungkus(
        SaberTerlambatBadge(
          dibuatPada: now.subtract(const Duration(days: 5)),
          status: ReportStatus.ditolak,
          sekarang: () => now,
        ),
      ),
    );

    expect(find.text('Terlambat'), findsNothing);
  });
}
