# Daftar Semua Laporan di Panel Petugas

- **Task**: T19
- **Status**: Selesai
- **Branch**: `feature/petugas-daftar-laporan`

## Tujuan

Petugas butuh satu daftar laporan dari seluruh warga, terurut dari yang
terbaru, supaya bisa memprioritaskan laporan yang masuk.

## Alur / Perilaku Baru

- Halaman `DaftarLaporanPetugasPage` menampilkan semua laporan lewat
  `SaberRepository.daftarLaporan()`.
- Ada state loading, kosong ("Belum ada laporan"), error dengan tombol coba lagi,
  dan pull-to-refresh.
- Rute baru `/petugas` diarahkan ke halaman ini.

## Perubahan Backend

Tidak ada. Memakai `SaberRepository` yang sudah ada.

## Cara Menguji

1. `flutter test test/features/daftar_laporan_petugas_test.dart`
2. Buka rute `/petugas` dan pastikan daftar tampil serta pull-to-refresh jalan.

## Catatan

Callback `onTapLaporan` sudah tersedia supaya layar detail (T20) bisa disambung
nanti tanpa mengubah halaman ini.
