# Logo Aplikasi

## Tujuan

Saber punya satu lambang tetap: robot penyedot sampah kecil dengan garis gerak
di kiri. Lambang ini dipakai sebagai ikon aplikasi, favicon, ikon PWA, ikon
iOS, dan logo di dalam aplikasi (splash, header masuk, pilih peran, brand
mark).

## Aset

| Berkas | Isi | Dipakai di |
| :---- | :---- | :---- |
| `assets/img/saber_icon.svg` | Master lambang (SVG resmi Owner, hijau `#03AB12`) | Sumber semua ikon launcher dan logo in-app |
| `assets/img/saber_icon.png` | Lambang hijau, latar transparan | Brand mark, header masuk, shell admin |
| `assets/img/saber_icon_white.png` | Lambang putih, latar transparan | Splash in-app, splash native Android + iOS, header pilih peran |

Lambang adalah **kereta penyedot sampah**: badan trapesium berlubang dua mata,
tutup miring di atas, dua garis gerak di kiri, dan dua roda di bawah. Sumber
kebenaran adalah `assets/img/saber_icon.svg`; PNG adalah hasil render dari
SVG itu. SVG lama (`saber_logo.svg`, `saber_logo_white.svg`) sudah dihapus.

Ikon aplikasi dibuat dari master SVG mengikuti gambar revisi: latar hijau
solid `#03AB12` + lambang putih di tengah, **tanpa lingkaran putih**. Ikon lama
(Android < 26, iOS, web) memakai gambar utuh; ikon adaptif Android memakai
lambang putih sebagai foreground di dalam lingkaran aman 66% dengan latar
`#03AB12` dari `colors.xml`.

## Cara regenerate aset

`C:\Users\Koman\AppData\Local\Temp\opencode\make_icon.py` (+ `render_svg.js`)
merender SVG lalu menulis ulang semua ikon di bawah. Butuh Node + `sharp`.

## Berkas ikon yang dihasilkan

- Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
  (48, 72, 96, 144, 192 px) dan `ic_launcher_foreground.png`
  (108, 162, 216, 324, 432 px, kanvas 108dp).
- Web: `web/favicon.png`, `web/icons/Icon-192.png`, `Icon-512.png`,
  `Icon-maskable-192.png`, `Icon-maskable-512.png`.
- iOS: seluruh berkas di `ios/Runner/Assets.xcassets/AppIcon.appiconset/`.
- `web/manifest.json` dan `web/index.html` memakai warna dan deskripsi Saber.

Splash native Android memakai `android/app/src/main/res/drawable-nodpi/splash_logo.png`
(lambang putih transparan, 512 px) di atas `#03AB12`, bukan ikon launcher di dalam
lingkaran putih. Android 12+ hanya menampilkan bagian tengah ikon, jadi lambang
ditempatkan di 45% kanvas supaya tidak menyentuh tepi. `values-v31` dan
`values-night-v31` mengatur splash Android 12+.
Splash in-app memakai `assets/img/saber_icon_white.png` (PNG putih transparan).

Ikon maskable memakai lambang 40% lebar supaya aman di dalam safe zone 80%.

## Perubahan aplikasi

- `SaberBrandMark` memakai PNG lambang hijau; halaman dengan latar hijau memakai
  `assets/img/saber_icon_white.png`.
- Splash menampilkan logo putih 120 px di atas nama aplikasi.
- Header layar masuk menampilkan logo berwarna di dalam lingkaran putih.
- Header pilih peran menampilkan logo putih.

## Cara Menguji

1. `flutter analyze` dan `flutter test`.
2. `flutter run`, cek splash, layar masuk, dan pilih peran menampilkan logo.
3. Pasang ulang APK di emulator, lalu lihat ikon Saber di launcher.
