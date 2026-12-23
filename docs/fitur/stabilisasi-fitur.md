# Stabilisasi Fitur: Backend Terhubung dan Alur Peran

- **Task**: Tahap 2 (Supabase) dan pengiavatan fitur T19-T35
- **Status**: Dikerjakan
- **Branch**: `feature/stabilisasi-fitur`

## Tujuan

Backend Supabase sudah ada di `main` (PR #13 Kesha), tapi aplikasinya masih
berjalan di data in-memory: `createSaberRepository()` melempar
`UnimplementedError` begitu kredensial Supabase terisi, layar auth hanya
menampilkan pesan "belum terhubung ke server", dan seluruh layar petugas
tidak pernah bisa dibuka dari login.

stabilisasi ini menyambungkan aplikasi ke backend Kesha, membuat peran
menentukan layar tujuan setelah masuk, dan menyatukan halaman admin,
peringkat, dan panel petugas yang masih terpisah.

## Pengguna yang terdampak

Warga, petugas, dan admin. Semua sekarang masuk lewat server yang sama dan
tiba di layar sesuai perannya.

## Alur / perilaku baru

1. Masuk atau daftar lewat layar auth memanggil `SaberRepository.masuk` atau
   `daftarAkun`. Kegagalan sandi ditampilkan sebagai pesan, bukan crash.
2. Setelah masuk, aplikasi membuka layar sesuai peran: warga ke `/warga`,
   petugas ke `/petugas`, admin ke `/admin`.
3. Panel petugas memakai `PetugasShellPage`: tab daftar laporan dan peta
   tugas. Menekan kartu laporan membuka detail, dan status yang berubah
   membuat daftar serta peta dimuat ulang.
4. Admin web memakai `AdminHomePage`: sidebar dengan tiga halaman (ringkasan,
   kode undangan, pengajuan petugas) dan tombol keluar.
5. Admin menyetujui atau menolak pengajuan lewat fungsi database
   `setujui_pengajuan` dan `tolak_pengajuan`, bukan dari aplikasi.

## Perubahan pada database, RLS, dan fungsi server

Tidak ada migration baru. Pemakai mengikuti objek yang sudah dibuat Kesha di
`supabase/migrations/`:

| Objek | Dipakai untuk |
| :---- | :---- |
| `profiles` | peran dan poin pengguna |
| `reports` + `laporan_dengan_status` | daftar laporan dan tanda terlambat |
| `report_status_log` | riwayat status dan notifikasi |
| `petugas_applications` | pengajuan sebagai petugas |
| `invite_codes` | kode undangan petugas |
| `papan_peringkat` | papan peringkat warga |
| `ringkasan_admin` | angka ringkasan admin |
| `pakai_kode_undangan` | naik peran warga ke petugas |
| `buat_kode_undangan` | membuat kode undangan sekali pakai |
| `setujui_pengajuan`, `tolak_pengajuan` | keputusan admin atas pengajuan |

Warga hanya membaca `papan_peringkat`, bukan `profiles` langsung, karena RLS
menyembunyikan profil orang lain dari warga.

## Perubahan di lapisan data

- `SaberRepository` tambah method auth (`masuk`, `daftarAkun`, `keluar`,
  `penggunaSaatIni`) dan method admin (`daftarPengajuanPetugas`,
  `prosesPengajuanPetugas`, `daftarKodeUndangan`, `buatKodeUndangan`,
  `ringkasanAdmin`).
- `lib/services/supabase/supabase_saber_repository.dart` adalah implementasi
  Supabase. `FakeSaberRepository` menirunya, jadi mode demo tetap jalan.
- `repository_factory.dart` memakai Supabase kalau `SUPABASE_URL` dan
  `SUPABASE_ANON_KEY` terisi.

## Cara menguji

1. `flutter analyze` dan `flutter test` harus lulus (88 test).
2. Isi `.env` dengan `SUPABASE_URL` dan `SUPABASE_ANON_KEY`, lalu jalankan
   migrasi `supabase/migrations/001` sampai `006` di SQL Editor Supabase.
3. Buat tiga akun uji di Dashboard Supabase (Authentication > Users > Add
   user, centang auto confirm). Email dan cara menetapkan peran admin ada di
   `supabase/README.md`; kredensial tidak boleh ditulis di repo ini.
4. Masuk sebagai admin, buat kode undangan, dan pastikan kode muncul di
   daftar. Masuk sebagai petugas, ubah status satu laporan, lalu pastikan
   poin pelapor naik dan papan peringkat ikut berubah.
5. Jalankan `supabase/tests/007_tes.sql` dan `supabase/tests/admin_test.sql`
   di SQL Editor untuk memastikan RLS dan trigger tetap benar.

## Catatan

- Shortcut: status "notifikasi sudah dibaca" belum disimpan karena belum ada
  tabel notifikasi; notifikasi diturunkan dari log status dan pengajuan.
  Upgrade kalau notifikasi perlu bertahan setelah aplikasi ditutup.
- Shortcut: foto laporan diunggah ke bucket `laporan` dengan path
  `{user_id}/{nama_file}.jpg`. Kalau muncul dua laporan tanpa foto, keduanya
  memakai path cadangan dan tidak bisa dibuka.
- Halaman "Login Web Admin" dari Stitch belum dibuat. Admin memakai layar
  auth yang sama, lalu langsung masuk ke `/admin`.
