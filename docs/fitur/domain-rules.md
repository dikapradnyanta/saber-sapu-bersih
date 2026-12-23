# Domain Rules dan Lapisan Data

- **Task**: Tahap 1 (domain) dan Tahap 0 (fondasi data)
- **Status**: Dikerjakan
- **Branch**: `feature/domain-rules`

## Tujuan

Aturan bisnis Saber (urutan status, duplikat, terlambat, poin) ditulis sebagai Dart
murni yang bisa dites tanpa database, supaya layar bisa memberi respons cepat
dan test bisa dijalankan di laptop mana pun.

Sekalian menyiapkan lapisan data: semua layar nanti membaca dari satu interface
`SaberRepository`, sehingga backend Supabase bisa diganti tanpa menyentuh UI.

## Alur / Perilaku Baru

Aturan baru di `lib/domain/`:

| Berkas | Aturan | Nilai |
| :---- | :---- | :---- |
| `geo.dart` | Jarak dua titik (haversine) | Radius bumi 6.371.000 m, sama dengan versi SQL |
| `report_status.dart` | Urutan status | Dilaporkan -> Diverifikasi -> Diangkut -> Selesai; Ditolak boleh di tahap aktif mana pun; status akhir tidak berubah |
| `duplicate.dart` | Laporan duplikat | jarak <= 50 m dan dibuat dalam 24 jam terakhir; Ditolak dan Selesai ikut dihitung |
| `overdue.dart` | Laporan terlambat | belum selesai dalam 48 jam; status Selesai dan Ditolak tidak pernah terlambat |
| `points.dart` | Poin | +10 saat laporan pertama kali menjadi Selesai; transisi tidak diizinkan tidak menambah poin |

Lapisan data baru:

- `lib/models.dart`: `Profile`, `Report`, `ReportStatusLog`, `UserRole`.
- `lib/services/repositories.dart`: interface `SaberRepository` + exception
  `DuplicateReportException` dan `InvalidStatusTransitionException`.
- `lib/services/fake/fake_saber_repository.dart`: implementasi in-memory.
- `lib/services/repository_factory.dart`: satu titik ganti sumber data.

## Perubahan Backend

Tidak ada. Semua aturan ini murni sisi aplikasi.

Folder `supabase/` sengaja tetap kosong. Migration, trigger, dan policies RLS
adalah tugas tahap 2 (Kesha).

### Aturan untuk data contoh

Data contoh hanya boleh hidup di memori Dart (`FakeSaberRepository`).

- Tidak ada berkas seed di `supabase/`.
- Tidak ada `INSERT` ke tabel aplikasi di berkas SQL mana pun.
- `test/data/supabase_seed_guard_test.dart` menjaga dua hal di atas, jadi
  kontaminasi tertangkap sebelum masuk database.

## Cara Menguji

1. `flutter test` - harus lulus semua (29 test).
2. `flutter analyze` - harus tanpa masalah.
3. Cek kosong: jalankan dengan `--dart-define=DEMO_MODE=false`, aplikasi tidak
   boleh menampilkan baris data contoh.
4. Cek titik ganti: `lib/services/repository_factory.dart` adalah satu-satunya
   tempat yang memilih sumber data.

## Catatan

- `AppEnv.demoMode` bawaan `true`, tapi otomatis mati begitu `SUPABASE_URL` dan
  `SUPABASE_ANON_KEY` terisi. Matikan manual dengan `--dart-define=DEMO_MODE=false`.
- `createSaberRepository()` melempar `UnimplementedError` kalau kredensial
  Supabase sudah ada karena `SupabaseSaberRepository` belum dibuat. Ini
  disengaja supaya backend tidak terlewat diam-diam.
- Batas radius 50 m diuji dengan 49 m (duplikat) dan 51 m (bukan duplikat),
  bukan 50 m, supaya test tidak rapuh karena pembulatan floating point.
- migration SQL untuk fungsi `haversine` di database harus memakai radius
  6.371.000 m juga, supaya hasilnya sama dengan Dart.
