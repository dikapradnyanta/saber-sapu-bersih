import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Penjaga: data contoh atau dummy tidak boleh masuk folder `supabase/`.
///
/// Isi folder itu dijalankan di database asli. Satu baris `INSERT` yang
/// tidak sengaja membuat data palsu sudah cukup untuk merusak demo dan
/// pengujian RLS.
final RegExp _polaBlokDollar = RegExp(r'\$\$.*?\$\$', dotAll: true);

final RegExp _polaInsertAplikasi = RegExp(
  r'insert\s+into\s+(public\.)?(profiles|reports|report_status_log|petugas_applications|invite_codes)',
  caseSensitive: false,
);

/// True bila SQL memiliki `INSERT INTO` ke tabel aplikasi di luar blok `$$ ... $$`.
bool adaInsertAplikasiTopLevel(String sql) {
  final String tanpaBlokFungsi = sql.replaceAll(_polaBlokDollar, '');
  return _polaInsertAplikasi.hasMatch(tanpaBlokFungsi);
}

void main() {
  test('tidak ada seed atau data dummy di folder supabase', () {
    final Directory folder = Directory('supabase');
    expect(folder.existsSync(), isTrue, reason: 'folder supabase/ harus ada');

    final List<File> berkas = folder
        .listSync(recursive: true)
        .whereType<File>()
        .where((File f) {
          final String jalur = f.path.replaceAll('\\', '/').toLowerCase();
          return jalur.endsWith('.sql') && !jalur.startsWith('supabase/tests/');
        })
        .toList();

    for (final File file in berkas) {
      final String isi = file.readAsStringSync();
      final String nama = file.path.replaceAll('\\', '/');

      expect(
        nama.toLowerCase(),
        isNot(contains('seed')),
        reason: '$nama Sustains data seed yang tidak boleh ada di database asli',
      );
      expect(
        adaInsertAplikasiTopLevel(isi),
        isFalse,
        reason: '$nama menyisipkan baris ke tabel aplikasi; data dummy tidak boleh masuk database asli',
      );
    }
  });

  test('guard mendeteksi insert top-level di luar blok dollar-quoting', () {
    const String sql = '''
      insert into public.invite_codes (kode, berlaku_sampai)
      values ('SB2026', now() + interval '30 days');
    ''';
    expect(adaInsertAplikasiTopLevel(sql), isTrue);
  });

  test('guard mengabaikan insert di dalam fungsi dollar-quoting (\$\$)', () {
    const String sql = r'''
      create or replace function public.handle_new_user() returns trigger
      language plpgsql as $$
      begin
        insert into public.profiles (id, nama, role) values (new.id, '', 'warga');
        return new;
      end $$;
    ''';
    expect(adaInsertAplikasiTopLevel(sql), isFalse);
  });
}
