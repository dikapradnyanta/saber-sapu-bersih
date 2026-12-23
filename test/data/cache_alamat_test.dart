import 'package:flutter_test/flutter_test.dart';
import 'package:saber/services/cache_alamat.dart';
import 'package:saber/services/lokasi.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('alamat tersimpan dibaca kembali', () async {
    await CacheAlamat.simpan(
      const AlamatRingkas(kecamatan: 'Denpasar Selatan', jalan: 'Jalan Raya Sesetan No. 142'),
    );

    final AlamatRingkas? hasil = await CacheAlamat.baca();

    expect(hasil, isNotNull);
    expect(hasil!.kecamatan, 'Denpasar Selatan');
    expect(hasil.jalan, 'Jalan Raya Sesetan No. 142');
  });

  test('belum ada alamat tersimpan menghasilkan null', () async {
    expect(await CacheAlamat.baca(), isNull);
  });
}
