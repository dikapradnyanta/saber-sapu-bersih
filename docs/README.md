# Dokumentasi

## Alur kerja Git

```
feature/<nama-fitur>  --PR-->  staging  --PR-->  main
```

- **Branch fitur** dibuat dari `staging` terbaru. Format nama: `feature/<nama-fitur>` (kecil, tanda hubung). Contoh: `feature/form-laporan`.
- **Bug fix** memakai `fix/<masalah>`. Format lain (refactor, docs) memakai `docs/`, `refactor/` dengan nama yang jelas.
- Semua perubahan masuk lewat **Pull Request**. Tidak ada push langsung ke `staging` atau `main`.
- PR selalu **ke `staging` terlebih dahulu**. Setelah `staging` stabil dan teruji, buat PR **dari `staging` ke `main`**.
- `main` hanya berisi rilis. Setelah rilis, `staging` disinkronkan ulang dari `main`.
- PR wajib lolos CI (`flutter analyze` dan `flutter test`) sebelum bisa di-merge. `main` dan `staging` dilindungi agar tidak bisa di-push langsung.

## Aturan Pull Request

- Judul PR: `[T##] ringkasan singkat`.
- Isi PR mengikuti template di `.github/PULL_REQUEST_TEMPLATE.md`.
- Perubahan tampilan wajib menyertakan tangkapan layar.
- Tidak boleh ada kunci rahasia (`service_role`, `.env`) di dalam commit.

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
