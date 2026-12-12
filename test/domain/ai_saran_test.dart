import 'package:flutter_test/flutter_test.dart';
import 'package:saber_sapu_bersih/domain/ai_saran.dart';

void main() {
  group('T39 - Pemetaan Saran AI', () {
    test('mengembalikan null bila label atau skor kosong/null', () {
      expect(hitungSaranAi(aiLabel: null, aiSkor: 0.8), isNull);
      expect(hitungSaranAi(aiLabel: '', aiSkor: 0.8), isNull);
      expect(hitungSaranAi(aiLabel: 'sampah', aiSkor: null), isNull);
    });

    test('mengembalikan Ya bila skor >= 0.7', () {
      expect(hitungSaranAi(aiLabel: 'sampah', aiSkor: 0.7), AiSaranStatus.ya);
      expect(hitungSaranAi(aiLabel: 'sampah', aiSkor: 0.95), AiSaranStatus.ya);
    });

    test('mengembalikan Ragu bila 0.4 <= skor < 0.7', () {
      expect(hitungSaranAi(aiLabel: 'sampah', aiSkor: 0.4), AiSaranStatus.ragu);
      expect(hitungSaranAi(aiLabel: 'sampah', aiSkor: 0.69), AiSaranStatus.ragu);
    });

    test('mengembalikan Tidak bila skor < 0.4', () {
      expect(hitungSaranAi(aiLabel: 'sampah', aiSkor: 0.39), AiSaranStatus.tidak);
      expect(hitungSaranAi(aiLabel: 'sampah', aiSkor: 0.1), AiSaranStatus.tidak);
    });
  });
}
