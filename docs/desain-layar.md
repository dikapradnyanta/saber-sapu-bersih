# Desain Layar Saber

Sumber desain tunggal Saber ada di **Google Stitch**:

**https://stitch.google.com/projects/12279516380436188162**

Isi project: satu *Design System* dan 35 layar (390×884 untuk HP, 1280×1024 untuk web admin).
Panduan gaya written ada di [design.md](../design.md) (warna, tipografi, bentuk, komponen).

## Aturan

1. Setiap layar wajib mengikuti desain di Stitch. Jangan mengarang tampilan baru kalau layar yang equivalents sudah ada.
2. `design.md` adalah acuan untuk nilai yang bisa drifted: warna, ukuran tipografi, radius, jarak, status laporan.
3. Kalau Stitch dan `design.md` berbeda: warna dan tipografi memakai nilai `design.md`, layout mengikuti Stitch. Catat selisihnya di PR.
4. Aset (ilustrasi, logo, ikon) dibuat sendiri. Jangan menyalin aset dari project Stitch maupun UI kit referensi.
5. PR yang mengubah tampilan wajib melampirkan **screenshot dari Stitch** sebagai acuan, bukan hanya screenshot aplikasi.
6. Status laporan memakai warna yang sama di semua tempat: daftar, detail, peta, dan dashboard.

## Pemetaan Layar Stitch ke Tugas

| Layar di Stitch | Tugas | Orang |
| :---- | :---- | :---- |
| Splash (Ilustrasi Dedaunan) | T29 | Dika |
| Onboarding, Onboarding 2 (Pantau Status), Onboarding 3 (Raih Poin) | T29 | Dika |
| Pilih Peran | T29 | Dika |
| Login (Varian Dedaunan), Daftar (Varian Dedaunan), Lupa Kata Sandi | T29 | Dika |
| Beranda Warga | T18 | Dika |
| Form Laporan | T13–T15 | Dika |
| Pilih Titik Lokasi | T14 | Dika |
| Laporan Terkirim | T15 | Dika |
| Riwayat Laporan | T18 | Dika |
| Detail Laporan | T18 | Dika |
| Peringkat Warga | T26 | Krysna |
| Profil Warga | T29 | Dika |
| Status Verifikasi Petugas | T32 | Dika |
| Pengajuan Petugas | T31 | Dika |
| Beranda Petugas (Peta Tugas) | T19 | Krysna |
| Detail Tugas Petugas | T20, T21 | Krysna |
| Peta Tugas Petugas | T23 | Krysna |
| Riwayat Tugas Petugas | T19 | Krysna |
| Profil Petugas | T19 | Krysna |
| Bukti Selesai Petugas | T21 | Krysna |
| Notifikasi | T32 | Dika |
| Login Web Admin | T33 | Krysna |
| Dashboard Web Admin | T33 | Krysna |
| Laporan Masuk Admin | T33 | Krysna |
| Analitik Wilayah Admin | T33 | Krysna |
| Pengaturan Admin | T33 | Krysna |
| Pengajuan Petugas Admin | T35 | Krysna |
| Kode Undangan Admin | T34 | Krysna |
| Peta Eskalasi Admin | T33 | Krysna |
| Pop-up & Toast Saber | Semua layar | Semua |
| Empty & Offline State Saber | Semua layar | Semua |

## Cara mengambil desain Stitch

- Di browser: buka project di atas, klik layar yang mau diimplementasikan.
- Lewat MCP Stitch: `get_project` untuk daftar layar, `get_screen` untuk isi dan token desain sebuah layar.
- Setelah layar jadi di aplikasi, bandingkan dengan desain Stitch dan tulis hasilnya di dokumen fitur di `docs/fitur/`.
