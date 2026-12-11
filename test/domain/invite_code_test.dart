import 'package:flutter_test/flutter_test.dart';
import 'package:saber/domain/invite_code.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 11);

  group('isKodeUndanganTerpakai', () {
    test('kode belum dipakai', () {
      expect(isKodeUndanganTerpakai(dipakaiPada: null), isFalse);
    });

    test('kode sudah dipakai', () {
      expect(isKodeUndanganTerpakai(dipakaiPada: now), isTrue);
    });
  });

  group('isKodeUndanganKedaluwarsa', () {
    test('kode masih berlaku', () {
      expect(
        isKodeUndanganKedaluwarsa(
          kedaluwarsaPada: now.add(masaBerlakuKodeUndangan),
          now: now,
        ),
        isFalse,
      );
    });

    test('kode lewat masa berlaku', () {
      expect(
        isKodeUndanganKedaluwarsa(
          kedaluwarsaPada: now.subtract(const Duration(days: 1)),
          now: now,
        ),
        isTrue,
      );
    });
  });

  group('isKodeUndanganBisaDipakai', () {
    test('kode baru boleh dipakai', () {
      expect(
        isKodeUndanganBisaDipakai(
          kedaluwarsaPada: now.add(masaBerlakuKodeUndangan),
          dipakaiPada: null,
          now: now,
        ),
        isTrue,
      );
    });

    test('kode terpakai tidak boleh dipakai lagi', () {
      expect(
        isKodeUndanganBisaDipakai(
          kedaluwarsaPada: now.add(masaBerlakuKodeUndangan),
          dipakaiPada: now,
          now: now,
        ),
        isFalse,
      );
    });

    test('kode kedaluwarsa tidak boleh dipakai', () {
      expect(
        isKodeUndanganBisaDipakai(
          kedaluwarsaPada: now.subtract(const Duration(days: 1)),
          dipakaiPada: null,
          now: now,
        ),
        isFalse,
      );
    });
  });
}
