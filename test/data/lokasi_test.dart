import 'package:flutter_test/flutter_test.dart';
import 'package:saber/services/lokasi.dart';

void main() {
  group('LokasiService.parseCari', () {
    test('membaca daftar hasil pencarian', () {
      final List<HasilAlamat> hasil = LokasiService.parseCari(
        '[{"lat":"-8.6705","lon":"115.2126",'
        '"display_name":"Jalan Tukad Yeh Aya, Denpasar"}]',
      );

      expect(hasil, hasLength(1));
      expect(hasil.first.label, 'Jalan Tukad Yeh Aya, Denpasar');
      expect(hasil.first.titik.latitude, closeTo(-8.6705, 1e-9));
      expect(hasil.first.titik.longitude, closeTo(115.2126, 1e-9));
    });

    test('melewati baris tanpa koordinat valid', () {
      final List<HasilAlamat> hasil = LokasiService.parseCari(
        '[{"lat":"abc","lon":"115.2","display_name":"x"},'
        '{"lat":"-8.67","lon":"115.21","display_name":"y"}]',
      );

      expect(hasil, hasLength(1));
      expect(hasil.first.label, 'y');
    });

    test('jawaban kosong menghasilkan daftar kosong', () {
      expect(LokasiService.parseCari('[]'), isEmpty);
    });
  });

  group('LokasiService.parseAlamat', () {
    test('membaca nama jalan dari koordinat', () {
      expect(
        LokasiService.parseAlamat(
          '{"display_name":"Jalan Tukad Yeh Aya No. 42, Denpasar"}',
        ),
        'Jalan Tukad Yeh Aya No. 42, Denpasar',
      );
    });

    test('nama kosong menghasilkan null', () {
      expect(LokasiService.parseAlamat('{"display_name":"  "}'), isNull);
      expect(LokasiService.parseAlamat('{}'), isNull);
    });
  });

  group('LokasiService.parseAlamatRingkas', () {
    test('membaca kecamatan dan jalan', () {
      final AlamatRingkas? hasil = LokasiService.parseAlamatRingkas(
        '{"address":{"road":"Jalan Raya Sesetan","house_number":"142",'
        '"suburb":"Sesetan","town":"Denpasar Selatan","city":"Denpasar"}}',
      );

      expect(hasil, isNotNull);
      expect(hasil!.kecamatan, 'Denpasar Selatan');
      expect(hasil.jalan, 'Jalan Raya Sesetan No. 142');
    });

    test('tanpa nomor rumah jalannya tanpa nomor', () {
      final AlamatRingkas? hasil = LokasiService.parseAlamatRingkas(
        '{"address":{"road":"Jalan Belimbing",'
        '"town":"Denpasar Utara","city":"Denpasar"}}',
      );

      expect(hasil!.jalan, 'Jalan Belimbing');
    });

    test('kota saja dilompati, turunannya dipakai', () {
      final AlamatRingkas? hasil = LokasiService.parseAlamatRingkas(
        '{"address":{"road":"Jalan Tukad Yeh Aya",'
        '"suburb":"Panjer","town":"Denpasar","city":"Denpasar"}}',
      );

      expect(hasil!.kecamatan, 'Panjer');
    });

    test('tanpa nama jalan menghasilkan null', () {
      expect(
        LokasiService.parseAlamatRingkas(
          '{"address":{"town":"Denpasar Selatan","city":"Denpasar"}}',
        ),
        isNull,
      );
      expect(LokasiService.parseAlamatRingkas('{}'), isNull);
      expect(LokasiService.parseAlamatRingkas('[]'), isNull);
    });
  });
}
