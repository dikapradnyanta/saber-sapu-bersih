# Design Guide - Saber (Sapu Bersih Sampah Liar)

Sumber desain tunggal Saber ada di **Google Stitch**: https://stitch.google.com/projects/12279516380436188162

Semua layar wajib mengikuti desain di project Stitch itu. Panduan gaya tertulis di bawah dipakai untuk nilai yang bisa berbeda atau berubah (warna, tipografi, radius, jarak, status laporan). Kalau Stitch dan dokumen ini berbeda: warna dan tipografi memakai nilai di sini, layout mengikuti Stitch. Pemetaan layar Stitch ke tugas ada di [docs/desain-layar.md](docs/desain-layar.md).

Panduan gaya visual aplikasi Saber, terinspirasi dari referensi UI kit bertema hijau/lingkungan yang dibagikan tim. Yang diambil hanya gaya dan pola layarnya. Ilustrasi, logo, dan nama dari referensi tidak dipakai; semua aset Saber dibuat sendiri.

Nilai warna di bawah adalah perkiraan dari gambar referensi. Sesuaikan lewat color picker bila ingin persis.

---

## 1. Karakter Visual

- **Segar dan ramah.** Hijau dominan, banyak ruang putih, sudut sangat membulat.
- **Ilustrasi sebagai pembuka.** Splash dan onboarding memakai ilustrasi flat berwarna (alam, tanaman, objek sederhana), bukan foto.
- **Satu aksi utama per layar.** Setiap layar punya satu tombol hijau besar di bagian bawah.
- **Minimalis.** Judul tebal, teks bantu abu-abu kecil, tanpa dekorasi berlebih.
- **Dua mode.** Referensi menyediakan light dan dark mode dengan jumlah layar sama. Untuk Saber, prioritaskan light mode dulu; dark mode bila waktu cukup.

---

## 2. Warna

### Light mode

| Peran | Nama token | Perkiraan hex | Pemakaian |
|---|---|---|---|
| Latar promosi / splash | `brandBackground` | `#03AB12` | Latar luar, kanvas presentasi |
| Primary | `primary` | `#03AB12` | Tombol utama, link, ikon aktif |
| Primary gelap | `primaryDark` | `#03AB12` | Teks di atas tombol terang, state ditekan |
| Aksen teal | `accent` | `#1F8C7A` | Indikator halaman aktif, badge kecil |
| Hijau muda (tint) | `primaryTint` | `#E4F8E6` | Latar chip, tombol "Learn more", lingkaran ilustrasi |
| Permukaan | `surface` | `#FFFFFF` | Kartu, layar |
| Teks utama | `textPrimary` | `#1F2937` | Judul, isi input |
| Teks sekunder | `textSecondary` | `#9AA1AD` | Subjudul, placeholder, label |
| Border input | `border` | `#DADDE4` | Garis tipis field |
| Disabled | `disabled` | `#C9CDD8` | Tombol Next belum aktif |
| Biru Facebook | `socialFacebook` | `#4A5A9A` | Tombol login sosial |
| Hitam Apple | `socialApple` | `#2B2B2B` | Tombol login sosial |

### Warna status laporan Saber (tambahan, tidak ada di referensi)

Selaraskan dengan status di Task Tracker dan Dashboard.

| Status | Warna |
|---|---|
| Dilaporkan | Biru `#3B82F6` |
| Diverifikasi | Teal `#1F8C7A` |
| Diangkut | Oranye `#F59E0B` |
| Selesai | Hijau `#03AB12` |
| Ditolak | Abu `#9AA1AD` |
| Terlambat (tanda) | Merah `#DC2626` |

### Dark mode (usulan)

- Latar layar `#12170F`, permukaan kartu `#1C2418`.
- Teks utama `#F3F6F1`, teks sekunder `#8C9786`.
- Primary tetap hijau `#03AB12`; di mode gelap naikkan sedikit kecerahannya (`#3FD82A`) agar terbaca.
- Border `#2C3627`.

---

## 3. Tipografi

Referensi memakai sans-serif geometris yang bersih (mirip Inter / Plus Jakarta Sans). Untuk Flutter, pakai **Plus Jakarta Sans** atau **Inter** lewat paket `google_fonts`.

| Gaya | Ukuran | Berat | Pemakaian |
|---|---|---|---|
| Display | 28-32 | Bold (700) | Judul splash, angka besar di dashboard |
| Title | 20-22 | SemiBold (600) | Judul layar ("Enter your phone number" versi Saber) |
| Subtitle | 16 | Medium (500) | Judul kartu |
| Body | 14 | Regular (400) | Penjelasan, keterangan laporan |
| Caption | 12 | Regular (400) | Teks bantu abu-abu, label field |
| Button | 14-16 | SemiBold (600) | Teks tombol |

Aturan:
- Judul layar rata kiri dan maksimal dua baris. Judul onboarding rata tengah.
- Teks bantu selalu `textSecondary`, satu atau dua baris saja.

---

## 4. Bentuk, Jarak, dan Elevasi

- **Radius.** Tombol dan field berbentuk pil (radius penuh, sekitar 24-28). Kartu dan sheet radius 20-24. Layar ilustrasi punya lengkungan di bawah gambar.
- **Grid jarak (kelipatan 4).** 4, 8, 12, 16, 24, 32. Margin samping layar 20-24.
- **Tinggi kontrol.** Tombol 48-52, field 48.
- **Elevasi.** Hampir datar. Pakai bayangan sangat halus hanya pada kartu yang melayang (logo di splash). Pemisah utama adalah warna latar dan ruang kosong.

---

## 5. Komponen

### Tombol utama
- Isi `primary`, teks putih, lebar penuh, radius pil, menempel dekat bawah layar.
- Disabled: isi `disabled`, teks putih redup. Aktif otomatis saat input valid.

### Tombol sekunder
- Latar putih, border `primary` 1-1,5 px, teks `primary`. Dipakai untuk aksi pendamping ("Tambah akun lain").

### Tombol teks / chip
- Chip `primaryTint` dengan teks `primary` kecil ("Learn more"). Tombol "Skip" berupa teks hijau kecil.

### Tombol login sosial
- Lebar penuh, radius pil, ikon di kiri, teks putih (Facebook, Apple) atau teks gelap dengan border (Google). Tautan "Or use email" di bawahnya, teks hijau kecil.

### Tombol bulat "lanjut"
- Lingkaran hijau dengan panah putih, dikelilingi cincin progres tipis. Dipakai di onboarding bersama "Skip".

### Field input
- Kontur pil, border `border` 1 px, label kecil di dalam field. Saat fokus, border berubah `primary` dan kursor tampil.
- Field nomor telepon: bendera atau kode negara di kiri, pemisah tipis, lalu nomor.

### Keypad numerik
- Grid 3 kolom, angka tanpa kotak, tanpa border, dengan tombol hapus berbentuk lingkaran di kanan bawah.

### Kotak kode verifikasi (OTP)
- Kotak kecil berjajar. Kotak aktif punya border hijau dan angka besar; yang sudah terisi berupa titik.

### Indikator halaman
- Tiga titik kecil. Aktif memakai `accent`, sisanya abu muda.

### Tombol kembali
- Ikon panah kiri dalam lingkaran abu sangat muda, di kiri atas.

### Ikon judul layar
- Ikon kecil berwarna hijau (dua nada) di atas judul layar, sebagai penanda konteks (profil, telepon, pesan).

### Bukti sosial
- Barisan avatar bulat bertumpuk dengan teks hijau kecil ("7.795 orang"). Untuk Saber bisa diganti jumlah laporan yang sudah diangkut.

---

## 6. Pola Layar

1. **Splash.** Logo di tengah dalam kartu putih membulat, nama aplikasi, tagline kecil, ilustrasi pemandangan di bagian bawah.
2. **Onboarding (3 halaman).** Ilustrasi dalam lingkaran tint, judul dua baris, deskripsi pendek, indikator titik, tombol Next atau panah bulat + Skip.
3. **Pilih cara masuk.** Ilustrasi di atas, tombol sosial bertumpuk, tautan email.
4. **Formulir data diri.** Ikon + judul, field bertumpuk, tombol Next di bawah (disabled sampai terisi).
5. **Nomor telepon dan kode verifikasi.** Satu input besar dengan keypad kustom di bawah.
6. **Layar sukses.** Ilustrasi, judul tebal, penjelasan, dua tombol (sekunder + utama).

---

## 7. Penerapan untuk Saber

### Pemetaan ke fitur
| Layar Saber | Pola yang dipakai |
|---|---|
| Splash dan onboarding (T29) | Pola 1 dan 2. Tiga halaman: lapor sampah, pantau status, kumpulkan poin |
| Pilih peran Warga / Petugas (T29) | Pola 3, dua kartu besar, bukan tombol sosial |
| Kode undangan petugas (T30) | Pola 5 dengan kotak OTP |
| Formulir pengajuan petugas (T31) | Pola 4 |
| "Pengajuan sedang diverifikasi" (T32) | Pola 6 |
| Form laporan (T13-T15) | Field pil, tombol foto besar, tombol Kirim hijau di bawah |
| Pesan duplikat ditolak (T17) | Kartu dengan ilustrasi kecil dan satu tombol |

### Tagline dan nama
- Nama: **Saber**. Tagline: **Sapu Bersih Sampah Liar**.
- Logo dan ilustrasi dibuat orisinal (misalnya sapu, tong sampah, truk pengangkut) dalam gaya flat dengan palet hijau-teal yang sama.

### Hal yang tidak boleh disalin
- Logo, ilustrasi, dan nama dari UI kit referensi. Pakai hanya sebagai acuan gaya.

---

## 8. Implementasi Flutter (ringkas)

```dart
final saberTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF03AB12),
    primary: const Color(0xFF03AB12),
    secondary: const Color(0xFF1F8C7A),
    surface: Colors.white,
  ),
  textTheme: GoogleFonts.plusJakartaSansTextTheme(),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(52),
      shape: const StadiumBorder(),
      textStyle: const TextStyle(fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: const BorderSide(color: Color(0xFFDADDE4)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: const BorderSide(color: Color(0xFF03AB12), width: 1.5),
    ),
  ),
);
```

Simpan warna dan jarak sebagai konstanta di satu berkas (misalnya `lib/core/theme.dart`) agar semua layar konsisten.

---

## 9. Daftar Periksa Konsistensi

- [ ] Setiap layar punya satu tombol utama hijau.
- [ ] Semua field dan tombol berbentuk pil, tinggi seragam.
- [ ] Teks bantu memakai `textSecondary`, tidak ada abu lain.
- [ ] Warna status laporan sama di daftar, detail, peta, dan dashboard.
- [ ] Tombol disabled terlihat jelas berbeda dari yang aktif.
- [ ] Kontras teks pada tombol hijau cukup (putih di atas `primary`).
- [ ] Ilustrasi memakai palet yang sama dan tidak diambil dari UI kit referensi.
