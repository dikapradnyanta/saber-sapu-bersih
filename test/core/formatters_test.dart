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

    test('id UUID diambil 6 karakter pertama tanpa tanda hubung', () {
      expect(
        nomorTiket('3f9a2c10-4b8e-4d21-9f3a-1234567890ab'),
        '#SBR-3F9A2C',
      );
    });

    test('id non-laporan pendek dipakai seluruhnya huruf besar', () {
      expect(nomorTiket('ab12'), '#SBR-AB12');
    });
  });
}
