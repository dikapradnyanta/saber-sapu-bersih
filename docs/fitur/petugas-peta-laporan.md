# Peta Titik Laporan di Panel Petugas

- **Task**: T23
- **Status**: Selesai
- **Branch**: `feature/petugas-peta-laporan`

## Tujuan

Petugas perlu melihat sebaran laporan berdasarkan lokasi supaya bisa
memprioritaskan panggilan berdasarkan jarak dan kepadatan.

## Alur / Perilaku Baru

- Halaman `PetaLaporanPetugasPage` menampilkan laporan yang punya koordinat
  valid sebagai marker di `flutter_map` dengan tile OpenStreetMap.
- Kamera mulai dari pusat Denpasar.
- Marker yang ditekan memanggil callback `onTapLaporan` supaya bisa disambung
  ke layar detail (T20).
- Laporan yang lewat 48 jam ditandai dengan warna status terlambat.
- Rute baru `/petugas/peta` diarahkan ke halaman ini.

## Perubahan Backend

Tidak ada. Memakai `SaberRepository.daftarLaporan()` yang sudah ada.

## Cara Menguji

1. `flutter test test/features/peta_laporan_petugas_test.dart`
2. Buka rute `/petugas/peta` dan pastikan marker muncul serta bisa ditekan.

## Catatan

Tile memakai server publik OpenStreetMap. Untuk produksi, ganti dengan provider
tile berbayar atau cache tile sendiri sesuai kebijakan penggunaan OSM.
