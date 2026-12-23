# Perbaikan UI Warga: Kirim Laporan, Menu Beranda, Peringkat, Profil

- **Status**: Dikerjakan
- **Branch**: `main`

## Tujuan

Dua hal yang dilaporkan dari aplikasi warga:

1. **Bug**: menu "Lapor" (dan dua menu layanan lain) di beranda tidak bisa
   ditekan. Kirim laporan pertama kali muncul notifikasi "gagal", kirim lagi
   muncul notifikasi "duplikat", dan laporan barunya tidak masuk di tab
   Laporan.
2. **Koreksi**: halaman Peringkat Warga dan Profil Warga belum mengikuti
   desain Stitch.

## Akar masalah bug kirim laporan

`_urlFoto()` di `SupabaseSaberRepository` mengembalikan `Future` dari
`createSignedUrl` **tanpa `await`** di dalam `try`. Error dari `Future` itu
tidak tertangkap `catch`, melainkan melempar ke pemanggil:

- `kirimLaporan()` sudah berhasil menyimpan baris laporan di database,
  tapi setelah itu `_laporanDariBaris()` gagal saat membuat signed URL foto
  → pengguna melihat "Laporan gagal dikirim. Coba lagi."
- Coba kirim lagi di titik yang sama → trigger duplikat database (SB001)
  menolak → pengguna melihat "Laporan duplikat".
- `daftarLaporan()` dan `laporanSaya()` memakai `Future.wait` atas
  `_laporanDariBaris()` → satu baris yang gagal membuat seluruh daftar
  gagal → tab Laporan selalu kosong.

Dua perbaikan:

- `return await ...createSignedUrl(...)` di dalam `try`, jadi error foto
  berubah jadi `null` (foto saja yang hilang, laporan tetap tampil).
- Bucket unggah foto salah nama (`lambar` → `laporan`), sehingga foto
  laporan tidak pernah tersimpan.

## Perubahan lain

| Layar | Perubahan |
| :---- | :---- |
| Beranda | Tile Lapor, Peta Titik, dan Poin Saya bisa ditekan; tombol "Lihat semua" dan banner kampanye jadi tombol; "Poin Saya" membuka tab Profil, "Lihat semua" Laporan Terdekat membuka tab Laporan |
| Shell warga | Halaman dibuat ulang tiap pindah tab, jadi laporan yang baru dikirim langsung muncul di tab Laporan |
| Peringkat | Layout Stitch: kepala hijau, panggung tiga teratas, lembar putih "Peringkat Lainnya", baris "Posisi Kamu"; tab periode Mingguan/Bulanan/Semua memakai angka dari server |
| Profil | Layout Stitch: kartu identitas, tiga kartu ringkasan (Laporan/Poin/Peringkat), "Akun & Preferensi", "Bantuan & Tentang", tombol "Keluar dari Akun" |
| Peta | Rute baru `/peta` untuk tile "Peta Titik", memakai `PetaLaporanPetugasPage` dengan tombol kembali |

## Perubahan backend

Migrasi baru `supabase/migrations/20261223000001_peringkat_periode.sql`:
view `papan_peringkat` sekarang juga membawa `poin_mingguan` dan
`poin_bulanan`, dihitung dari log status `Selesai`. View lama dan hak aksesnya
tetap sama.

## Cara menguji

1. `flutter analyze` dan `flutter test` (118 test).
2. Masuk sebagai warga, tekan tile **Lapor** di beranda, isi form, kirim.
   Laporan harus langsung masuk ke tab Laporan tanpa notifikasi gagal.
3. Kirim lagi di titik yang sama untuk memastikan pesan duplikat masih muncul
   dan baris pertama tetap ada di riwayat.
4. Cek halaman Peringkat (podium + tab periode) dan Profil (ringkasan
   kontribusi + daftar menu).

## Catatan

- Shortcut: filter periode di papan peringkat memakai agregasi server per
  minggu dan per bulan, bukan periode yang bisa dipilih bebas. Upgrade kalau
  perlu filter tanggal khusus.
- Shortcut: sakelar "Notifikasi Status Laporan" di profil belum disimpan di
  server, jadi hanya berlaku selama aplikasi terbuka.
- Shortcut: baris "Data Diri & Alamat" dan "Panduan Pelaporan" di profil
  masih berupa dialog isi, belum layar tersendiri.
