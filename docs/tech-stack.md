# Tech Stack Saber

Dokumen ini menyebut seluruh teknologi yang dipakai Saber, alasan pilihannya, dan versi yang dipakai. Kalau ada perubahan, perbarui dokumen ini di PR yang sama.

---

## Ringkasan

| Lapisan | Teknologi | Versi |
|---|---|---|
| Aplikasi | Flutter | 3.32.4 (stable, dipin di CI) |
| Bahasa | Dart | ^3.8.1 |
| Backend | Supabase (Postgres, Auth, Storage, Realtime) |-hosted |
| Peta | flutter_map + OpenStreetMap | ^8.3.2 |
| Lokasi | geolocator | ^14.0.2 |
| Foto | image_picker | ^1.2.1 |
| Klasifikasi AI | Google ML Kit Image Labeling (on-device) | ^0.15.0 |
| Font | Plus Jakarta Sans + Fira Code (dibundel) | — |
| Konfigurasi | flutter_dotenv | ^6.0.2 |
| Desain | Google Stitch | project 12279516380436188162 |
| CI/CD | GitHub Actions + ruleset | — |
| Dokumentasi | Markdown di `docs/` | — |

---

## Aplikasi

- **Flutter 3.32.4** untuk Android dan iOS, plus Flutter Web untuk dashboard admin.
  Versi dipin di `.github/workflows/ci.yml` supaya analyze dan test lokal sama dengan yang dijalankan CI.
- **Dart ^3.8.1** (constraint SDK di `pubspec.yaml`).
- **Material 3** dengan tema sendiri di `lib/core/theme.dart`. Warna, tipografi, dan bentuk diambil dari [design.md](../design.md).

### Paket

| Paket | Dipakai untuk |
|---|---|
| `supabase_flutter` | Auth, Postgres, Storage, Realtime |
| `flutter_map` + `latlong2` | Peta laporan dan peta tugas petugas (OpenStreetMap, tanpa API key) |
| `geolocator` | Mengambil koordinat pengguna saat membuat laporan |
| `image_picker` | Ambil foto sampah dari kamera atau galeri |
| `google_mlkit_image_labeling` | Deteksi jenis sampah di perangkat (saran saja, tidak pernah menentukan status) |
| `flutter_dotenv` | Membaca `SUPABASE_URL` dan `SUPABASE_ANON_KEY` dari `.env` |
| `shared_preferences` | Menyimpan alamat terakhir yang berhasil dideteksi di header beranda |
| `cupertino_icons` | Ikon bawaan Flutter |
| `flutter_lints` (dev) | Linter bawaan `flutter create` |

---

## Backend: Supabase

Satu proyek Supabase dipakai untuk semua kebutuhan, jadi tidak ada server sendiri yang harus dijalankan.

| Fitur | Pemakaian di Saber |
|---|---|
| Auth | Email dan nomor telepon untuk warga; peran petugas lewat kode undangan atau pengajuan |
| Postgres | Tabel `reports`, `profiles`, `report_status_log`, `petugas_applications`, `invite_codes`, dan view `ringkasan_admin` |
| Storage | Bucket `laporan` untuk foto laporan |
| Realtime | Pembaruan status laporan secara langsung di daftar dan peta |
| RLS | Satu policies per peran: warga hanya melihat laporan miliknya, petugas melihat tugasnya, admin melihat semua |

Aturan penting (status berurutan, duplikat 50 m dalam 24 jam, poin +10, hitung terlambat) ditulis dua kali dengan hasil identik: di Dart untuk unit test dan tampilan, dan sebagai fungsi atau trigger di database sebagai pengaman yang tidak bisa dilewati aplikasi.

> `service_role` key tidak pernah dipakai di aplikasi. Kalau butuh, hanya lewat SQL Editor atau CLI di mesin sendiri.

---

## AI

- **Google ML Kit Image Labeling** (on-device) untuk memberi saran jenis sampah dari foto laporan.
- Saran ini hanya ditampilkan ke pengguna. Status dan poin selalu ditentukan aturan tetap di kode dan database, dan aplikasi tetap jalan kalau AI gagal.
- Cadangan: **Teachable Machine (TFLite)** kalau ML Kit tidak tersedia di perangkat target.

---

## Desain

- **Google Stitch** adalah sumber desain tunggal: <https://stitch.google.com/projects/12279516380436188162>
  Satu *Design System* dan 35 layar (390×884 untuk HP, 1280×1024 untuk web admin).
- **design.md** adalah panduan gaya tertulis: warna, tipografi, radius, jarak, dan warna status laporan.
- Pemetaan layar Stitch ke tugas ada di [desain-layar.md](desain-layar.md).
- Ilustrasi, logo, dan ikon dibuat sendiri oleh tim. Aset dari Stitch maupun dari UI kit referensi tidak disalin.
- Font Plus Jakarta Sans dan Fira Code dibundel di `assets/fonts/` (lisensi SIL OFL), bukan diambil dari internet saat runtime. Daftar aset yang masih dibutuhkan ada di [aset-dibutuhkan.md](aset-dibutuhkan.md).

---

## CI/CD

- **GitHub Actions** dengan satu job bernama `Analyze dan Test`: `flutter analyze` lalu `flutter test`. Tidak ada deploy otomatis.
- Job berjalan untuk push ke `main` dan `staging`, dan untuk PR ke keduanya.
- **GitHub ruleset** `Saber CI - main` dan `Saber CI - staging`:
  - wajib lewat Pull Request,
  - wajib status check `Analyze dan Test` lulus,
  - branch tidak bisa dihapus,
  - `main` juga tidak boleh di-force-push.
- Alur branch: `feature/<nama-fitur>` → PR → `staging` → PR → `main`. Promo ke `main` memakai merge commit supaya riwayat `staging` tetap menjadi leluhur `main` dan PR berikutnya tidak bentrok.

---

## Repo dan Tool

| Tool | Guna |
|---|---|
| Git + GitHub | Branch, PR, review, CI |
| Google Sheets | Task Tracker dan Panduan sebagai sumber rencana kerja |
| Flutter 3.32.4 | SDK lokal; wajib versi ini agar sama dengan CI |
| Dart | Bahasa; lint memakai `flutter_lints` |

---

## Struktur Repo

```
lib/
  core/      Tema, warna, konfigurasi runtime
  domain/    Aturan murni Dart + unit test
  data/      Akses Supabase (repository)
  features/  Layar dan logika per fitur
supabase/
  migrations/ Skema SQL, trigger, fungsi, kebijakan RLS
docs/
  fitur/     Dokumentasi tiap fitur
  tech-stack.md
  desain-layar.md
design.md    Panduan gaya visual
```

---

## Menjalankan di Lokal

```bash
flutter pub get
cp .env.example .env   # isi SUPABASE_URL dan SUPABASE_ANON_KEY
flutter run             # aplikasi
flutter run -d chrome   # dashboard admin web
flutter test            # unit test
flutter analyze         # linter
```
