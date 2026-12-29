# SaBer (Sapu Bersih Sampah Liar)

Aplikasi mobile & web Flutter untuk pelaporan dan penanganan sampah liar. Warga dapat memotret dan melaporkan titik sampah liar berbasis GPS, petugas memverifikasi dan menindaklanjuti di peta hingga tuntas, dan admin mengelola petugas serta eskalasi laporan melalui panel web.

## Identitas

| | |
| :--- | :--- |
| Tim | Kelompok 4 (Dika, Kesha, Krysna) |
| Mata kuliah | Pemrograman Mobile (IF23P1903) |
| Judul aplikasi | SaBer (Sapu Bersih Sampah Liar) |

| Anggota | Fokus utama |
| :--- | :--- |
| Dika | Aplikasi warga, onboarding, integrasi AI |
| Kesha | Skema dan keamanan Supabase, trigger, fungsi database |
| Krysna | Panel petugas, peta, papan peringkat, admin web |

## Fitur

1. **Lapor sampah liar (Warga)**: ambil foto, rekam titik GPS otomatis (beserta info akurasi), pilih titik manual di peta OpenStreetMap, dan kirim keterangan serta jenis sampah.
2. **Saran AI (on-device)**: deteksi foto otomatis dengan Google ML Kit Image Labeling untuk memberi saran apakah foto berisi sampah (`ya` / `ragu` / `tidak`).
3. **Riwayat & detail laporan**: pantau daftar laporan dengan pola *offline-first* (`SharedPreferences`), sinkronisasi latar belakang, *optimistic UI*, *pull-to-refresh*, serta *vertical timeline stepper* perubahan status.
4. **Papan peringkat & poin warga**: poin `+10` untuk setiap laporan yang selesai ditangani, panggung 3 besar (Mingguan / Bulanan / Semua), dan *smart-pin* **Posisi Kamu** yang otomatis memudar saat baris peringkat terlihat di daftar.
5. **Tugas & peta petugas**: ringkasan KPI (`Baru Masuk`, `Perlu Angkut`, `Terlambat`), peta interaktif OpenStreetMap dengan penanda status, verifikasi/penolakan laporan dengan catatan, dan unggah foto bukti bersih.
6. **Admin panel (Web)**: ringkasan statistik, manajemen kode undangan petugas sekali pakai, persetujuan/penolakan pengajuan petugas, serta peta eskalasi laporan terlambat.
7. **Splash & onboarding**: splash screen dengan ilustrasi latar dan logo SaBer, onboarding 3 langkah, pemilihan peran, serta autentikasi berbasis peran (Warga, Petugas, Admin).

## Aturan bisnis

- **Anti-duplikat**: laporan baru ditolak jika sudah ada laporan lain dalam radius **50 meter** dalam **24 jam** terakhir.
- **Status berurutan**: perpindahan status wajib mengikuti alur `Dilaporkan -> Diverifikasi -> Diangkut -> Selesai` (atau `Ditolak` dari tahap aktif mana pun); loncat status ditolak baik di Dart maupun di database.
- **Poin `+10`**: diberikan otomatis saat status berubah menjadi `Selesai`, hanya sekali per laporan.
- **Penanda `Terlambat`**: dihitung otomatis (tidak disimpan) jika laporan aktif belum tuntas lebih dari **48 jam** sejak dibuat (`Ditolak` tidak ditandai terlambat).
- **AI hanya saran**: hasil AI tidak memblokir pengiriman laporan dan aplikasi tetap berjalan jika AI gagal.

| Kasus | Hasil yang diharapkan |
| :--- | :---: |
| Jarak 33 m, selisih 2 jam | Duplikat (ditolak) |
| Jarak 111 m | Bukan duplikat (diterima) |
| 48 jam sejak dibuat | Terlambat (`47 jam 59 menit` belum) |
| Loncat `Dilaporkan` → `Diangkut` | Ditolak |

## Teknologi

- Flutter (stable) dan Dart 3
- `supabase_flutter` untuk autentikasi, database Postgres + RLS, Storage, dan Realtime
- `flutter_map` + OpenStreetMap (`latlong2`) untuk peta interaktif
- `geolocator` & `image_picker` untuk lokasi GPS dan kamera/galeri
- `google_mlkit_image_labeling` untuk deteksi foto sampah on-device (Android/iOS)
- `provider` untuk state management dan `shared_preferences` untuk cache lokal *offline-first*
- `flutter_svg` untuk aset vektor

## Struktur proyek

```text
lib/
├── core/       # tema, warna, formatter, router, konfigurasi env
├── domain/     # aturan bisnis murni Dart (haversine, status, duplikat, terlambat, poin)
├── models/     # model data (fromMap / toMap)
├── screens/    # layar aplikasi (warga, petugas, admin)
├── services/   # repository (Supabase & fake in-memory), lokasi, AI, cache lokal
├── state/      # state management (SaberState offline-first & optimistic UI)
└── widgets/    # komponen UI yang dipakai ulang
```

## Desain

Tampilan mengikuti desain **Google Stitch** project **SaBer**
(link: https://stitch.google.com/projects/12279516380436188162) dengan palet
utama hijau `#03AB12` (primer), teal `#1F8C7A` (aksen), dan permukaan `#FFFFFF`.
Seluruh token desain didefinisikan di `lib/core/theme.dart` dan [design.md](design.md).

Aset utama di `assets/img/`:

| File | Dipakai di |
| :--- | :--- |
| `assets/img/saber_icon.svg` | Logo vektor SaBer |
| `assets/img/saber_icon.png` | Logo SaBer hijau untuk latar terang |
| `assets/img/saber_icon_white.png` | Logo SaBer putih untuk splash & header gelap |
| `assets/img/saber_splash_bg.jpg` | Latar splash screen & header halaman |
| `assets/img/saber_onboard_report.svg` | Ilustrasi onboarding langkah 1 |
| `assets/img/saber_onboard_track.svg` | Ilustrasi onboarding langkah 2 |
| `assets/img/saber_onboard_points.svg` | Ilustrasi onboarding langkah 3 |
| `assets/img/saber_svc_report.svg` | Ikon layanan Lapor di beranda |
| `assets/img/saber_svc_map.svg` | Ikon layanan Peta Titik di beranda |
| `assets/img/saber_svc_points.svg` | Ikon layanan Poin Saya di beranda |

## Cara menjalankan

Prasyarat: Flutter SDK (stable terbaru), proyek Supabase (opsional untuk mode online), dan emulator Android / perangkat fisik / Chrome (untuk admin web).

```bash
git clone https://github.com/dikapradnyanta/saber-sapu-bersih.git
cd saber-sapu-bersih
flutter pub get
cp .env.example .env
flutter run
```

Untuk menjalankan panel Admin Web:

```bash
flutter run -d chrome
```

> Tanpa `.env` yang terisi, aplikasi berjalan menggunakan data in-memory (mode demo). Dengan `.env` terisi (`SUPABASE_URL` dan `SUPABASE_ANON_KEY`), aplikasi terhubung ke Supabase.

### Akun uji

| Peran | Email | Kata sandi |
| :--- | :--- | :--- |
| Admin | `admin@saber.test` | `saber123` |
| Petugas | `petugas@saber.test` | `saber123` |
| Warga | `warga@saber.test` | `saber123` |

Analisis kode dan unit test:

```bash
flutter analyze
flutter test
```

Build APK release:

```bash
flutter build apk --release
```

## Unit test

Aturan bisnis dan alur fitur diuji di folder `test/`:

1. `test/domain/` — perhitungan jarak haversine, aturan duplikat (33 m vs 111 m), transisi status berurutan, deteksi `Terlambat` (48 jam), dan pemberian poin `+10`.
2. `test/data/` — CRUD laporan, cache alamat, penyimpanan lokal *offline-first*, dan repository admin/petugas.
3. `test/features/` — splash & onboarding, form laporan, riwayat laporan, peringkat warga (*smart-pin*), daftar & peta petugas, detail laporan (*timeline stepper*), badge terlambat, dan panel admin web.

## Screenshot

Screenshot aplikasi (perangkat Android):

| Beranda Warga | Detail Laporan |
| :---: | :---: |
| ![Beranda Warga](screenshots/01_beranda.png) | ![Detail Laporan](screenshots/02_detail.png) |

| Peringkat Warga | Profil Warga |
| :---: | :---: |
| ![Peringkat Warga](screenshots/03_peringkat.png) | ![Profil Warga](screenshots/04_profil_warga.png) |

| Peta Tugas Petugas | Detail Tugas Petugas |
| :---: | :---: |
| ![Peta Tugas Petugas](screenshots/05_peta_petugas.png) | ![Detail Tugas Petugas](screenshots/06_detail_petugas.png) |

| Riwayat Tugas Petugas | Profil Petugas |
| :---: | :---: |
| ![Riwayat Tugas Petugas](screenshots/08_riwayat_petugas.png) | ![Profil Petugas](screenshots/07_profil_petugas.png) |

| Dashboard Admin Web |
| :---: |
| ![Dashboard Admin Web](screenshots/09_admin_web.png) |
