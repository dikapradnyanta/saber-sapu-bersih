# Saber - Sapu Bersih Sampah Liar

> Lapor dulu, keburu diangkut Saber.

Saber adalah aplikasi mobile untuk melaporkan sampah liar. Warga memotret sampah, lokasinya direkam otomatis lewat GPS, lalu petugas memverifikasi dan mengangkutnya. Setiap laporan yang selesai ditangani memberi poin kepada pelapor.

Proyek Kelompok 4, dikerjakan 9-13 Desember 2026.

---

## Fitur

### Warga
- Lapor sampah liar dengan foto, titik GPS (dengan info akurasi), dan keterangan
- Pilih titik manual di peta bila GPS kurang akurat
- Riwayat dan status laporan sendiri
- Poin untuk setiap laporan yang selesai, serta papan peringkat

### Petugas
- Daftar semua laporan dan peta titik laporan (OpenStreetMap)
- Verifikasi atau tolak laporan, lalu ubah status sesuai urutan
- Tanda **Terlambat** untuk laporan yang belum ditangani lebih dari 48 jam
- Saran AI (ya / ragu / tidak) apakah foto benar sampah

### Admin (web)
- Ringkasan: jumlah petugas, kontributor, dan pengajuan menunggu
- Buat kode undangan sekali pakai dengan masa berlaku
- Setujui atau tolak pengajuan petugas beserta catatan

### Aturan sistem
- **Duplikat ditolak** bila ada laporan dalam radius 50 m dalam 24 jam terakhir
- **Status berurutan.** Loncat status ditolak, misalnya Dilaporkan langsung ke Diangkut
- **Poin +10** saat laporan menjadi Selesai, hanya sekali per laporan
- **Terlambat dihitung**, tidak disimpan. Dihitung dari waktu laporan dibuat (laporan Ditolak tidak ditandai)
- **AI hanya saran.** Status dan poin selalu ditentukan aturan pasti, dan aplikasi tetap jalan bila AI gagal

---

## Alur Status Laporan

```
Dilaporkan -> Diverifikasi -> Diangkut -> Selesai
     \
      -> Ditolak
```

Setiap perubahan dicatat di tabel `report_status_log` untuk audit dan demo.

---

## Peran Pengguna

| Peran | Cara mendapat peran |
|---|---|
| Warga | Pilihan default saat onboarding |
| Petugas | Memasukkan kode undangan, atau mengajukan lewat formulir dan disetujui admin |
| Admin | Dibuat manual lewat dashboard Supabase |

Peran hanya diubah oleh fungsi database di server, tidak pernah oleh aplikasi.

---

## Teknologi

| Bagian | Teknologi |
|---|---|
| Aplikasi | Flutter (Android, iOS) dan Flutter Web untuk admin |
| Backend | Supabase (Auth, Postgres, Storage, Realtime) |
| Keamanan data | Row Level Security (RLS) per peran |
| Peta | flutter_map + OpenStreetMap (tanpa API key) |
| Lokasi dan foto | geolocator, image_picker |
| AI | Google ML Kit Image Labeling (on-device); cadangan Teachable Machine (TFLite) |
| Notifikasi | Realtime Supabase; FCM bila waktu cukup |

---

## Arsitektur

```
lib/
  core/      Tema, warna, dan konfigurasi runtime
  domain/    Aturan murni Dart + unit test (haversine, status, duplikat, Terlambat, poin)
  data/      Akses Supabase (repository)
  features/  Layar dan logika per fitur (warga, petugas, admin, onboarding)
supabase/
  migrations/ Skema SQL, trigger, fungsi, dan kebijakan RLS
docs/
  fitur/     Dokumentasi setiap fitur
```

Prinsip utama:
- Aturan penting (duplikat, status, poin) ditulis **dua kali dengan hasil identik**: di Dart untuk uji dan tampilan, dan di database sebagai pengaman yang tidak bisa dilewati aplikasi.
- Rumus haversine memakai jari-jari bumi yang sama di Dart dan SQL (6.371.000 m).

### Tabel utama
- `profiles` - data pengguna, peran, dan poin (poin hanya diubah trigger)
- `reports` - laporan beserta foto, koordinat, status, `ai_label`, dan `ai_skor`
- `report_status_log` - riwayat perubahan status
- `petugas_applications` - pengajuan menjadi petugas
- `invite_codes` - kode undangan petugas
- `ringkasan_admin` (view) - data ringkasan untuk admin web

---

## Cara Menjalankan

### Prasyarat
- Flutter SDK (versi stabil terbaru)
- Akun dan proyek Supabase
- Android Studio / Xcode untuk emulator atau perangkat

### Langkah

1. **Clone repositori**
   ```bash
   git clone https://github.com/dikapradnyanta/saber-sapu-bersih.git
   cd saber-sapu-bersih
   ```

2. **Pasang dependensi**
   ```bash
   flutter pub get
   ```

3. **Siapkan Supabase**
   - Buat proyek baru di Supabase.
   - Jalankan semua file di `supabase/migrations/` secara berurutan lewat SQL Editor.
   - Buat bucket Storage bernama `laporan` untuk foto.
   - Buat akun admin manual di dashboard Supabase, lalu atur perannya.

4. **Atur kunci proyek**

   Salin contoh konfigurasi, lalu isi URL dan anon key dari proyek Supabase Anda.
   ```bash
   cp .env.example .env
   ```
   ```
   SUPABASE_URL=https://<project>.supabase.co
   SUPABASE_ANON_KEY=<anon-key>
   ```
   Jangan pernah memasukkan `service_role` key ke aplikasi atau repositori.

   Tanpa `.env` yang terisi, aplikasi jalan dengan data in-memory (mode demo).
   Dengan `.env` terisi, aplikasi memakai Supabase sungguhan: akun, laporan,
   pengajuan petugas, dan kode undangan dibaca dan ditulis ke database.

5. **Jalankan aplikasi**
   ```bash
   flutter run
   ```
   Untuk admin web:
   ```bash
   flutter run -d chrome
   ```

### Akun uji

Tiga akun uji dibuat manual di Dashboard Supabase (Authentication > Users >
Add user, centang auto confirm). Email, kata sandi, dan cara menetapkan
peran admin ada di [supabase/README.md](supabase/README.md); jangan pernah
menuliskan kredensial di repo ini.

### Menjalankan tes
```bash
flutter test
```

Tiga contoh uji yang harus lulus di Dart maupun SQL:

| Kasus | Hasil yang diharapkan |
|---|---|
| Jarak 33 m, selisih 2 jam | Duplikat |
| Jarak 111 m | Bukan duplikat |
| 48 jam sejak dibuat | Terlambat (47 jam 59 menit belum) |

---

## Deploy Web Admin ke Vercel

Deploy otomatis: setiap `push` ke `main` membangun web admin lalu menerbitkannya
ke Vercel (proyek `saber`, tim `dhika26550-8235s-projects`).

| Secret GitHub | Isi |
|---|---|
| `VERCEL_TOKEN` | Token Vercel (deploy + link proyek) |
| `SUPABASE_URL` | URL proyek Supabase |
| `SUPABASE_ANON_KEY` | Anon key (publishable) Supabase |

Alurnya (`.github/workflows/deploy-web.yml`):

```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
vercel deploy build/web --prod
```

Vercel mengabaikan berkas titik, jadi `.env` tidak bisa ikut ter-deploy.
Nilai Supabase untuk web diunci lewat `--dart-define` (lihat `lib/core/app_env.dart`).

Deploy manual (butuh Vercel CLI):

```bash
flutter build web --release --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
vercel deploy build/web --prod
```

---

## Catatan

- GPS kurang akurat di dalam ruangan. Gunakan pilih titik manual di peta untuk pengujian.
- ML Kit hanya berjalan di Android dan iOS, tidak di web.
- Saber tidak terkait Satgas Saber Pungli.

---

## Alur Kerja Git

Semua perubahan masuk lewat Pull Request: `feature/<nama-fitur>` → `staging` → `main`.
CI menjalankan `flutter analyze` dan `flutter test` untuk setiap PR, dan `staging` serta `main` dilindungi agar tidak bisa di-push langsung.

Aturan lengkap ada di [docs/README.md](docs/README.md).

---

## Tim

Kelompok 4

| Nama | Fokus utama |
|---|---|
| Dika | Aplikasi warga, onboarding, integrasi AI |
| Kesha | Skema dan keamanan Supabase, trigger, fungsi database |
| Krysna | Panel petugas, peta, papan peringkat, admin web |

---

## Panduan Desain

Sumber desain tunggal Saber adalah **Google Stitch**: https://stitch.google.com/projects/12279516380436188162

- Pemetaan layar Stitch ke tugas: [docs/desain-layar.md](docs/desain-layar.md)
- Gaya visual (warna, tipografi, radius, jarak): [design.md](design.md)

## Dokumentasi Fitur

Setiap fitur punya dokumen di [docs/fitur/](docs/fitur). Template dan aturan lengkap ada di [docs/README.md](docs/README.md).

## Tech Stack

Daftar teknologi dan versinya ada di [docs/tech-stack.md](docs/tech-stack.md).

## Lisensi

Proyek tugas kuliah. [lisensi asset dll nanti disni]
