# Selisih UI: Stitch vs Implementasi Saat Ini

Dokumen ini dipakai sebagai bahan revisi bersama.

- Sumber desain: Stitch project `12279516380436188162` (mobile 390×884,
  desktop 1280×1024).
- Implementasi yang dibandingkan: branch `staging` (commit `5818917`).
- Cara cek ulang: jalankan app (`flutter run` / `flutter build web`) lalu
  bandingkan dengan layar Stitch yang/node id-nya disebut.

> Status per 13 Des 2026: seluruh layar **Admin Web** sudah dibangun ulang
> mengikuti desain Stitch di branch `feature/admin-web-panel`. Daftar selisih
> di bawah dipakai sebagai*rangkuman kondisi awal*, bukan daftar kerjaan
> yang masih terbuka. Sisa yang belum dikerjakan ada di bagian
> "Yang belum dikerjakan".

## Admin Web (scope Krysna)

| Layar Stitch | Node | Yang sudah ada di kode | Yang belum ada / beda |
| --- | --- | --- | --- |
| Dashboard | `node_15222585803283299982` | Shell sidebar gelap, kartu ringkasan (Total Petugas / Kontributor / Total Admin) | Topbar (user, pencarian, tombol **Ekspor Data**), grafik laporan mingguan, kartu **Eskalasi Pos**, aksi **Terima/Tolak** langsung di tabel dashboard, kartu ringkasan memakai metrik Stitch (Total Laporan / Laporan Tuntas / Sedang Diangkut / Terlambat) |
| Login Web Admin | `node_3483297882338964428` | — | Layar login admin khusus tidak ada; web masih memakai alur auth aplikasi biasa |
| Kode Undangan | `node_768552674240226161` | Daftar kode (kode, dibuat, kedaluwarsa, dipakai) | Field generator: **Wilayah Penugasan**, **Kuota**, **Masa Berlaku**; kolom & aksi tabel (salin, nonaktifkan, riwayat pakai) |
| Pengajuan Petugas Admin | `node_9616501202532644984` | Daftar pengajuan + tombol setuju/tolak | Filter (status, peran, wilayah), pencarian, detail pengajuan (dokumen, catatan admin, riwayat) |
| Laporan Masuk | `node_4925859707762713126` | — | Halaman belum ada di menu sidebar |
| Analitik Wilayah | `node_2162892961283007168` | — | Halaman belum ada di menu sidebar |
| Pengaturan | `node_11633764806625936682` | — | Halaman belum ada (juga menu Bantuan) |
| Peta Eskalasi | `node_12651219692609056672` | — | Peta/kartu eskalasi belum ada di panel admin |

Sidebar saat ini hanya memuat: **Ringkasan**, **Kode Undangan**,
**Pengajuan Petugas**, lalu **Keluar**.

## Warga (scope sendiri)

| Layar Stitch | Yang sudah ada | Yang belum ada / beda |
| --- | --- | --- |
| Profil Warga | Kartu identitas (nama, peran, poin) | ~~Baris statistik, blok **Data Diri & Alamat**, aksi **Ganti Peran ke Petugas**, **Status Laporan**, **Panduan Pelaporan**, **Tentang Saber v1.0.0**, tombol **Keluar dari Akun**~~ — semua sudah ada (lihat `perbaikan-warga-ui.md`); yang tersisa hanya layar "Data Diri & Alamat" dan "Panduan Pelaporan" yang masih dialog |
| Peringkat Warga | Daftar peringkat | ~~Layout Stitch belum diikuti~~ — panggung tiga teratas, lembar putih, dan baris "Posisi Kamu" sudah ada; tab periode memakai agregasi mingguan/bulanan dari server |
| Lupa Kata Sandi | Formulir ada | Belum terhubung ke Supabase `resetPasswordForEmail` |

Catatan tambahan yang ditemukan saat cek: membuka `/admin` tanpa sesi admin
menampilkan "Memuat ringkasan..." karena `ringkasanAdmin()` mengembalikan null
dan `daftarProfil()` dipanggil sebagai `FutureBuilder`.

## Yang sudah dikerjakan di sisi warga (cabut dari daftar di atas)

- Data laporan, riwayat, notifikasi, pengajuan petugas, dan status verifikasi
  sekarang memakai akun yang sedang login (sebelumnya `warga-1` hardcode).
- Tombol **Keluar** di Profil Warga sudah menyambungkan ke `repo.keluar()` lalu
  kembali ke layar login.
- Alamat pada form laporan memakai koordinat (belum ada layanan geocoding).

## Yang sudah dikerjakan di sisi admin web

- Panel admin dibangun ulang: sidebar grup **MENU** (Ringkasan, Laporan Masuk,
  Pengajuan Petugas, Kode Undangan, Analitik Wilayah) dan **UMUM**
  (Pengaturan, Bantuan, Keluar), plus topbar pencarian, notifikasi, identitas
  admin, dan kartu unduh aplikasi petugas.
- **Dashboard**: 4 KPI (Total Laporan, Laporan Tuntas, Sedang Diangkut,
  Terlambat >48j), grafik laporan mingguan, kartu Eskalasi Pos, kartu Kode
  Aktif, pengajuan petugas dengan aksi Terima/Tolak, gauge Progres
  Penanganan, dan Rata-rata Respons.
- **Laporan Masuk**: filter status + kecamatan, tabel laporan, panel inspector
  kanan untuk foto, detail, dan penugasan petugas.
- **Pengajuan Petugas**: antrean + detail pendaftar dengan Terima/Tolak.
- **Kode Undangan**: generator (wilayah, kuota, masa berlaku) dan daftar kode
  dengan aksi salin, cabut, arsip, hapus.
- **Analitik Wilayah**: KPI, performa per kecamatan, peta sebaran titik, dan
  petugas paling responsif.
- **Peta Eskalasi**, **Pengaturan**, dan **Bantuan** sudah ada di menu.
- **Login Web Admin** layar khusus; build web diarahkan ke panel admin.
- Data: `invite_codes` dapat wilayah/kuota/status, `reports` dapat
  `petugas_id`; migrasi `007` menambah RPC `tugaskan_petugas` dan
  `buat_kode_undangan(wilayah, kuota)`.

## Yang belum dikerjakan

- Pemetaan borough masih kasar per kuadran koordinat karena tabel laporan
  belum punya kolom wilayah (lihat `shortcut` di `lib/screens/admin/admin_stats.dart`).
- Topbar admin belum punya pencarian sungguhan, dan tombol pesan/notifikasi
  belum membuka apa pun.
- Pengaturan admin belum tersimpan ke server, hanya state di perangkat.
- Halaman warga (Profil, Peringkat) sudah mengikuti desain Stitch; yang
  tersisa Lupa Kata Sandi yang belum terhubung ke `resetPasswordForEmail`.
