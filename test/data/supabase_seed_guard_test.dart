import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Penjaga: data contoh atau dummy tidak boleh masuk folder `supabase/`.
///
/// Isi folder itu dijalankan di database asli. Satu baris `INSERT` yang
/// tidak sengaja membuat data palsu sudah cukup untuk merusak demo dan
/// pengujian RLS.
void main() {
  test('tidak ada seed atau data dummy di folder supabase', () {
    final Directory folder = Directory('supabase');
    expect(folder.existsSync(), isTrue, reason: 'folder supabase/ harus ada');

    final List<File> berkas = folder
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) => f.path.toLowerCase().endsWith('.sql'))
        .toList();

    final RegExp polaInsert = RegExp(
      r'insert\s+into\s+(public\.)?(profiles|reports|report_status_log|petugas_applications|invite_codes)',
      caseSensitive: false,
    );

    for (final File file in berkas) {
      final String isi = file.readAsStringSync();
      final String nama = file.path.replaceAll('\\', '/');

      expect(
        nama.toLowerCase(),
        isNot(contains('seed')),
        reason: '$nama Sustains data seed yang tidak boleh ada di database asli',
      );
      expect(
        polaInsert.hasMatch(isi),
        isFalse,
        reason: '$nama menyisipkan baris ke tabel aplikasi; data dummy tidak boleh masuk database asli',
      );
    }
  });
}
