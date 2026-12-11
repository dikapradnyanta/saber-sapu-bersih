import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/ai_saran.dart';

void main() {
  group('verdict AI', () {
    test('label sampah dengan skor tinggi berarti ya', () {
      expect(verdictDariLabel(['Trash can', 'Plastic bottle'], 0.92), VerdictAi.ya);
    });

    test('label sampah dengan skor rendah berarti ragu', () {
      expect(verdictDariLabel(['Plastic bag'], 0.55), VerdictAi.ragu);
    });

    test('label yang tidak menunjuk sampah berarti tidak', () {
      expect(verdictDariLabel(['Sneaker', 'Human face'], 0.99), VerdictAi.tidak);
    });

    test('tanpa label berarti tidak', () {
      expect(verdictDariLabel([], 0), VerdictAi.tidak);
    });

    test('kata kunci harus utuh, bukan potongan kata', () {
      expect(labelMenunjukSampah('Scanned document'), isFalse);
      expect(labelMenunjukSampah('Tin can'), isTrue);
    });
  });
}
