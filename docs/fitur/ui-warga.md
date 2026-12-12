# UI warga: onboarding, autentikasi, dan laporan

- **Task**: T29, T18, T13-T15
- **Status**: Dikerjakan
- **Branch**: `feature/ui-warga`

## Tujuan

Layar warga Saber dibangun mengikuti desain di Google Stitch (390 x 884), mulai dari
splash, onboarding, pilih peran, masuk dan daftar, sampai beranda, riwayat laporan,
detail laporan, form laporan, dan layar laporan terkirim.

Semua layar membaca data dari `SaberRepository`, jadi begitu backend Supabase aktif
layar yang sama langsung memakai data asli.

Tampilan disamakan dengan Stitch sejauh asetnya tersedia: warna, tipografi, radius,
jarak, dan susunan elemen mengikuti token Stitch. Foto dan ilustrasi Stitch tidak
disalin; posisinya diisi placeholder. Daftar aset yang dibutuhkan ada di
[aset-dibutuhkan.md](../aset-dibutuhkan.md).

## Alur / Perilaku Baru

Layar yang dibuat:

| Layar | Stitch | Rute |
| :---- | :---- | :---- |
| Splash | Splash (Ilustrasi Dedaunan) | `/` |
| Onboarding 1-3 | Onboarding, Onboarding 2, Onboarding 3 | `/onboarding` |
| Pilih Peran | Pilih Peran | `/pilih-peran` |
| Masuk dan Daftar | Login (Varian Dedaunan), Daftar (Varian Dedaunan) | `/login` |
| Lupa Kata Sandi | Lupa Kata Sandi | `/lupa-sandi` |
| Beranda + navigasi bawah | Beranda Warga | `/warga` |
| Riwayat Laporan | Riwayat Laporan | tab Laporan |
| Detail Laporan | Detail Laporan | dari daftar laporan |
| Form Laporan | Form Laporan, Pilih Titik Lokasi | `/form-laporan` |
| Laporan Terkirim | Laporan Terkirim | setelah kirim |
| Peringkat Warga | Peringkat Warga | tab Peringkat |
| Profil Warga | Profil Warga | tab Profil |

Perilaku penting:

- Navigasi bawah punya lima tab: Beranda, Laporan, Lapor (tombol bulat tengah),
  Peringkat, dan Profil.
- Form laporan memakai aturan duplikat dari `lib/domain/duplicate.dart`: kartu lokasi
  menunjukkan "Ada laporan serupa dalam radius 50m" sebelum laporan dikirim, dan
  pengiriman ditolak dengan pesan jelas kalau titik dianggap duplikat.
- Layar daftar menampilkan keadaan kosong kalau tidak ada data, bukan data palsu.
- Masuk dan daftar baru belum terhubung ke server. Menekan tombol masuk menampilkan
  pesan bahwa backend belum aktif, lalu membuka beranda supaya alur bisa dicoba.

## Perubahan Backend

Tidak ada. `supabase/` tetap kosong.

Semua data contoh hidup di `FakeSaberRepository` (in-memory). Datenya tidak pernah
dimasukkan ke database.

## Cara Menguji

1. `flutter test` (33 test) dan `flutter analyze`.
2. `flutter run` di emulator: cek splash, tiga halaman onboarding, pilih peran, masuk,
   beranda, riwayat, form laporan, dan peta.
3. `flutter run --dart-define=DEMO_MODE=false` untuk melihat keadaan kosong.
4. Di form laporan, tekan "Kirim Laporan" di titik yang sama dengan laporan contoh untuk
   melihat penolakan duplikat.

## Catatan

- Font Plus Jakarta Sans dan Fira Code dibundel di `assets/fonts/` (lisensi SIL OFL).
  Paket `google_fonts` sebelumnya dipakai dan membuat aplikasi macet (ANR) di emulator
  tanpa internet, karena fontnya diunduh saat runtime.
- Ilustrasi digambar sendiri dengan `CustomPaint` (sapu, tong sampah, alur status,
  bintang poin). Aset Stitch tidak disalin, sesuai aturan desain.
- Warna dan tipografi memakai nilai `design.md`, yang cocok dengan design system Stitch.
- `android/app/build.gradle.kts` sekarang dikunci ke `compileSdk = 36` dan
  `ndkVersion = 27.0.12077973` karena plugin geolocator, image_picker, dan ML Kit
  demanding versi itu.
- Foto yang diambil dari kamera belum diunggah ke server, jadi belum ada pratinjau.
  Pratinjau baru bisa ditambahkan setelah bucket Storage siap.
- Peta memakai `flutter_map` dengan tile OpenStreetMap, jadi butuh koneksi internet.
- Nomor tiket format `#SBR-0482` dibuat dari id laporan dengan helper
  `nomorTiket()` di `lib/core/formatters.dart`.
- Tab Peringkat dan Profil dibuat di branch ini untuk melengkapi navigasi bawah, walau
  di `docs/desain-layar.md` tabel itu masuk area Krysna. Kalau Krysna juga mengerjakan
  kedua layar, pembagiannya perlu dibicarakan.
