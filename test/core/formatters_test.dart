import 'package:flutter_test/flutter_test.dart';
import 'package:saber/core/formatters.dart';

void main() {
  group('nomorTiket', () {
    test('id laporan jadi nomor tiket empat digit', () {
      expect(nomorTiket('laporan-482'), '#SBR-0482');
    });

    test('angka kurang dari empat digit diberi nol di depan', () {
      expect(nomorTiket('laporan-7'), '#SBR-0007');
    });

    test('huruf pada id dibuang', () {
      expect(nomorTiket('abc1def2'), '#SBR-0012');
    });
  });
}
