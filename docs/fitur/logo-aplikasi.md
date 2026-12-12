# Logo Aplikasi

## Tujuan

Saber punya satu lambang tetap: truk sampah kecil dengan garis gerak di kiri.
Lambang ini dipakai sebagai ikon aplikasi, favicon, ikon PWA, ikon iOS, dan
logo di dalam aplikasi (splash, header masuk, pilih peran, brand mark).

## Aset

| Berkas | Isi | Dipakai di |
| :---- | :---- | :---- |
| `assets/img/saber_logo.svg` | Versi utama berwarna | Latar terang: header masuk, brand mark, splash ikon |
| `assets/img/saber_logo_white.svg` | Versi satu warna putih | Latar hijau tua: splash, header pilih peran, ikon aplikasi |

Bagian yang semula putih (jendela kabin dan pusat roda) diubah menjadi lubang
tembus pandang, bukan isian putih. Jadi logo tetap bersih di latar warna apa
pun dan tidak perlu versi terpisah per latar.

Ikon aplikasi dibuat dari versi putih di atas latar `primaryDark` (`#2F7A2A`),
supaya lambangnya tetap terbaca di launcher terang maupun gelap.

## Berkas ikon yang dihasilkan

- Android: `android/app/src/main/res/mipmap-*/ic_launcher.png`
  (48, 72, 96, 144, 192 px).
- Web: `web/favicon.png`, `web/icons/Icon-192.png`, `Icon-512.png`,
  `Icon-maskable-192.png`, `Icon-maskable-512.png`.
- iOS: seluruh berkas di `ios/Runner/Assets.xcassets/AppIcon.appiconset/`.
- `web/manifest.json` dan `web/index.html` memakai warna dan deskripsi Saber.

Splash native Android memakai `android/app/src/main/res/drawable-nodpi/splash_logo.png`
(logo putih transparan, 512 px) di atas `#2F7A2A`, bukan ikon launcher di dalam
lingkaran putih. `values-v31` dan `values-night-v31` mengatur splash Android 12+.

Ikon maskable memakai logo lebih kecil (52% lebar) supaya aman di dalam safe
zone 80%.

## Perubahan aplikasi

- `SaberBrandMark` memakai SVG logo; otomatis pilih versi putih saat warnanya
  `onPrimary`.
- Splash menampilkan logo putih 200 px di atas nama aplikasi.
- Header layar masuk menampilkan logo berwarna di dalam lingkaran putih.
- Header pilih peran menampilkan logo putih.

## Cara Menguji

1. `flutter analyze` dan `flutter test`.
2. `flutter run`, cek splash, layar masuk, dan pilih peran menampilkan logo.
3. Pasang ulang APK di emulator, lalu lihat ikon Saber di launcher.
