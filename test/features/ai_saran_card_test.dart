import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saber/features/petugas/widgets/ai_saran_card.dart';

void main() {
  Widget bungkus({String? label, double? skor}) => MaterialApp(
        home: Scaffold(
          body: AiSaranCard(aiLabel: label, aiSkor: skor),
        ),
      );

  testWidgets('saran AI menampilkan label dan kesimpulan', (tester) async {
    await tester.pumpWidget(bungkus(label: 'trash', skor: 0.9));

    expect(find.text('Saran Analisis AI'), findsOneWidget);
    expect(find.textContaining('trash'), findsOneWidget);
    expect(find.textContaining('ya'), findsOneWidget);
  });

  testWidgets('label sampah dengan skor rendah ditandai ragu', (tester) async {
    await tester.pumpWidget(bungkus(label: 'trash', skor: 0.5));

    expect(find.textContaining('ragu'), findsOneWidget);
  });

  testWidgets('tanpa data AI menampilkan pesan kosong', (tester) async {
    await tester.pumpWidget(bungkus());

    expect(find.text('Tidak ada saran AI'), findsOneWidget);
    expect(find.text('Saran Analisis AI'), findsNothing);
  });
}
