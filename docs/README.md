# Dokumentasi

- [Tech stack](tech-stack.md) - daftar teknologi, versi, dan alasannya.
- [Struktur folder](struktur-folder.md) - lapisan kode Saber dan aturan maintenansinya.
- [Desain layar](desain-layar.md) - pemetaan layar Google Stitch ke tugas.
- [Panduan gaya](../design.md) - warna, tipografi, radius, dan jarak.
- [Tangkapan layar](screenshot/) - tangkapan layar fitur di folder `screenshot/`.
- [Logo aplikasi](fitur/logo-aplikasi.md) - aset logo, varian warna, dan ikon app.
- [Alamat asli di header beranda](fitur/alamat-header-beranda.md) - lokasi GPS di beranda dan cache alamat terakhir.
- [Stabilisasi fitur](fitur/stabilisasi-fitur.md) - backend terhubung, alur peran, dan admin web.

## Alur kerja Git

```
feature/<nama-fitur>  --PR-->  staging  --PR-->  main
```

- **Branch fitur** dibuat dari `staging` terbaru. Format nama: `feature/<nama-fitur>` (kecil, tanda hubung). Contoh: `feature/form-laporan`.
- **Bug fix** memakai `fix/<masalah>`. Format lain (refactor, docs) memakai `docs/`, `refactor/` dengan nama yang jelas.
- Semua perubahan masuk lewat **Pull Request**. Tidak ada push langsung ke `staging` atau `main`.
- PR selalu **ke `staging` terlebih dahulu**. Setelah `staging` stabil dan teruji, buat PR **dari `staging` ke `main`**.
- Promo ke `main` di-merge dengan **merge commit** (bukan rebase atau squash). Alasannya: rebase menulis ulang commit jadi punya SHA baru, sehingga commit `staging` dan `main` bercabang dan PR berikutnya bentrok. Dengan merge commit, commit `staging` menjadi leluhur `main` dan PR berikutnya selalu bersih.
- `main` hanya berisi rilis. Setelah rilis, `staging` tidak perlu disinkronkan ulang karena commit-nya sudah ada di `main`. Fitur baru tetap dibuat dari `staging` terbaru.
- PR wajib lolos CI (`flutter analyze` dan `flutter test`) sebelum bisa di-merge. `main` dan `staging` dilindungi ruleset agar tidak bisa di-push langsung.

## Aturan Pull Request

- Judul PR: `[T##] ringkasan singkat`.
- Isi PR mengikuti template di `.github/PULL_REQUEST_TEMPLATE.md`.
- Perubahan tampilan wajib menyertakan tangkapan layar, dan kalau ada desainnya, tangkapan layar dari Google Stitch.
- Tidak boleh ada kunci rahasia (`service_role`, `.env`) di dalam commit.

## Aturan desain

Sumber desain tunggal Saber adalah **Google Stitch**: https://stitch.google.com/projects/12279516380436188162

- Setiap layar wajib mengikuti desain di Stitch. Warna, tipografi, radius, dan jarak memakai nilai di [design.md](../design.md).
- Aset (ilustrasi, logo, ikon) dibuat sendiri, tidak disalin dari Stitch maupun UI kit referensi.
- Pemetaan layar Stitch ke tugas ada di [desain-layar.md](desain-layar.md).

## Dokumentasi fitur

Setiap fitur atau fix wajib punya dokumen di `docs/fitur/`:

```
docs/fitur/<nama-fitur>.md
```

Salin `docs/template-fitur.md` sebagai awal, lalu isi. Nama file mengikuti nama branch (tanpa awalan `feature/`).

Isi minimal:

- Tujuan fitur dan masalah yang diselesaikan
- Pengguna yang terdampak
- Alur atau perilaku baru (termasuk perubahan aturan bisnis)
- Perubahan pada database, RLS, dan fungsi server
- Cara menguji

Dokumen ini ikut direview di PR yang sama.
