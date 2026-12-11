# Daftar Aset yang Dibutuhkan Saber

Semua aset visual di bawah ini ada di desain Google Stitch
(project `12279516380436188162`). Aset Stitch **tidak disalin** ke repo ini.
Dokumen ini hanya mencatat nama, fungsi, dan tempat pakainya supaya tim bisa
menyiapkan file aslinya.

Selama aset belum tersedia, aplikasi memakai placeholder (lihat bagian
[Placeholder Saat Ini](#placeholder-saat-ini)).

---

## 1. Foto dan Ilustrasi

| Nama file di Stitch | Isi | Dipakai di | Ukuran di desain | Saran format |
|---|---|---|---|---|
| `saber_splash_leaf_bg.jpg` | Foto dedaunan tropis, dipakai sebagai latar header | 15 layar: pilih peran, masuk, daftar, lupa sandi, beranda, form laporan, pilih titik lokasi, riwayat, detail, laporan terkirim, peringkat, profil, notifikasi, pengajuan petugas, status verifikasi | menutup penuh (`object-cover`) | JPG, minimal 1170 x 2532 px (3x) |
| `uploads/image-b75f25.png` | Ilustrasi dedaunan tropis full-bleed untuk layar splash | Splash | menutup penuh | PNG atau JPG, minimal 1170 x 2532 px |
| `uploads/gemini_generated_image_v37hjjv37hjjv37h-1bc712.jpg` | Siluet botani putih, diletakkan di kaki splash dengan `mix-blend-mode: screen` | Splash (footer) | lebar penuh, tinggi bebas | JPG, PNG dengan alpha lebih mudah |
| `saber_onboard_report.jpg` | Ilustrasi warga memotret titik sampah liar | Onboarding 1, kartu kampanye di Beranda, kartu ringkasan di Detail Laporan | 260x230 px (onboarding), 96x96 px (kartu), 80x80 px (detail) | JPG, minimal 780 x 690 px |
| `saber_onboard_track.jpg` | Ilustrasi truk petugas mengangkut sampah | Onboarding 2, thumbnail baris laporan di Riwayat | 268x230 px (onboarding), 56x56 px (baris) | JPG, minimal 804 x 690 px |
| `saber_onboard_points.jpg` | Ilustrasi lencana poin kontributor lingkungan | Onboarding 3 | 260x230 px | JPG, minimal 780 x 690 px |

## 2. Ikon Layanan (Ikon Foto, Bukan Material Symbols)

Stitch memakai foto kecil untuk tiga tile layanan, sementara ikon lain di
Stitch memakai Material Symbols (sudah tersedia di Flutter sebagai
`Icons.*`).

| Nama file di Stitch | Isi | Dipakai di | Ukuran di desain |
|---|---|---|---|
| `saber_svc_report.jpg` | Ikon kamera atau citizen reporting | Tile "Lapor" di Beranda, tombol ambil foto di Form Laporan, thumbnail baris laporan | 48x48 px (tile), 64x64 px (form), 56x56 px (baris) |
| `saber_svc_map.jpg` | Ikon peta titik | Tile "Peta Titik" di Beranda, kartu lokasi di Form Laporan | 48x48 px, 48x48 px |
| `saber_svc_points.jpg` | Ikon bintang / lencana poin | Tile "Poin Saya" di Beranda, thumbnail baris laporan di Riwayat dan Notifikasi | 48x48 px, 56x56 px |

## 3. Font

Sudah tersedia dan sudah dipakai aplikasi (dibundel di `assets/fonts/`):

| Nama | Bobot | Sumber |
|---|---|---|
| `PlusJakartaSans-400/500/600/700.ttf` | 400, 500, 600, 700 | Google Fonts, lisensi SIL Open Font License 1.1 |
| `FiraCode-400/500.ttf` | 400, 500 | Google Fonts, lisensi SIL Open Font License 1.1 |

> Font sengaja dibundel, bukan diambil lewat paket `google_fonts`, supaya
> tampilan tidak bergantung koneksi internet. Paket `google_fonts` pernah
> dipakai dan menyebabkan aplikasi macet (ANR) di emulator tanpa internet.

## 4. Aset Dinamis (Bukan File, Tapi Perlu Disiapkan)

| Kebutuhan | Keterangan |
|---|---|
| Foto laporan | Berasal dari kamera pengguna (`image_picker`) dan diunggah ke bucket Storage `laporan`. Selama backend belum ada, foto hanya tampil sebagai placeholder abu. |
| Avatar warga | Stitch memakai inisial dalam lingkaran, jadi tidak butuh file aset. |
| Peta | Tile OpenStreetMap via `flutter_map`, bukan aset lokal. |
| Lencana lencana emas di Peringkat | Stitch memakai ikon Material Symbols (`military_tech`), bukan foto. |

---

## Placeholder Saat Ini

| Bagian | Placeholder di kode | Placeholder di Stitch |
|---|---|---|
| Latar header | `SaberHeaderBackground` (gradasi hijau polos + scrim) di `lib/core/widgets.dart` | `saber_splash_leaf_bg.jpg` + scrim `primary-dark/80` |
| Foto laporan dan baris daftar | `SaberPhotoPlaceholder` (kotak putih + ikon kamera) di `lib/core/widgets.dart` | foto unggahan (`saber_svc_report.jpg` / `saber_onboard_track.jpg`) |
| Ilustrasi onboarding | `SaberIllustrationView` (gambar `CustomPaint`) di `lib/core/widgets.dart` | `saber_onboard_report.jpg`, `saber_onboard_track.jpg`, `saber_onboard_points.jpg` |
| Siluet botani kaki splash | Tidak ada | `uploads/gemini_generated_image_v37hjjv37hjjv37h-1bc712.jpg` |

Semua placeholder ditandai dengan komentar `PLACEHOLDER:` di kode, supaya
cari-replace mudah saat asetaset asli sudah siap.

## Cara Menquirrelkan Aset Asli

1. Unduh file asli dari Stitch (klik gambar di editor Stitch, lalu unduh).
2. Simpan ke `assets/img/` dengan nama seperti di tabel atas.
3. Daftarkan foldernya di `pubspec.yaml` pada bagian `assets:`.
4. Ganti widget placeholder dengan `Image.asset('assets/img/<nama>')`:
   - `SaberHeaderBackground` untuk latar header,
   - `SaberPhotoPlaceholder` untuk foto laporan,
   - `SaberIllustrationView` untuk ilustrasi onboarding.
5. Hapus komentar `PLACEHOLDER:` yang terkait.
