# Alamat Asli di Header Beranda

- **Task**: Permintaan(user): pakai alamat asli saat ini, simpan alamat terakhir
- **Status**: Dikerjakan
- **Branch**: `feature/alamat-header-beranda`

## Tujuan

Header beranda warga menampilkan alamat yang diketik manual
(`Denpasar Selatan` / `Jl. Tukad Yeh Aya No. 42`), padahal baris itu bukan
lokasi pengguna. Semua pengguna melihat alamat yang sama, dan tidak cocok
dengan titik di peta.

Perubahan ini membuat header beranda menampilkan lokasi pengguna yang
sesuai, dan menyimpan alamat terakhir supaya header tidak kosong saat GPS
atau jaringan sedang gagal.

## Pengguna yang terdampak

Warga. Petugas dan admin tidak berubah karena mereka memakai `alamat` dari
laporan yang sudah tersimpan.

## Alur / Perilaku Baru

1. Beranda dibuka: header membaca alamat tersimpan lebih dulu, lalu mencoba
   lokasi GPS device.
2. Titik GPS dikirim ke reverse geocoding Nominatim. Header menampilkan
   kecamatan (baris atas) dan nama jalan + nomor (baris bawah).
3. Alamat yang berhasil dideteksi disimpan di perangkat, jadi dipakai lagi
   di kunjungan berikutnya.
4. Kalau GPS ditolak, GPS mati, atau jaringan gagal, alamat tersimpan tetap
   dipakai. Kalau belum pernah ada alamat tersimpan, header menampilkan
   "Lokasi belum terdeteksi".
5. Mengetuk area lokasi di header mencoba mendeteksi ulang.

## Perubahan Backend

Tidak ada. Tidak ada migration, tidak ada kolom baru.

Alamat disimpan di perangkat (`shared_preferences`), bukan di database, jadi
tidak tersinkron antar akun dan hilang kalau aplikasi dihapus.

## Perubahan di Lapisan Data

| Berkas | Isi |
| :---- | :---- |
| `lib/services/lokasi.dart` | `AlamatRingkas` + `LokasiService.alamatRingkasDariKoordinat` + `LokasiService.parseAlamatRingkas` |
| `lib/services/cache_alamat.dart` | `CacheAlamat.baca` dan `CacheAlamat.simpan` (shared_preferences) |
| `lib/screens/warga/beranda/beranda_warga_page.dart` | `_HeaderLokasi` jadi `StatefulWidget`, isi alamat dari lokasi |
| `lib/services/fake/fake_saber_repository.dart` | Koordinat data demo disesuaikan ke alamat yang ditulis (sebelumnya 1-4 km meleset) |

`LokasiService` yang sudah ada tetap dipakai untuk pencarian dan reverse
geocoding di layar pilih titik lokasi. Tidak ada API key baru.

## Cara Menguji

1. `flutter analyze` dan `flutter test` (113 test).
2. `flutter run` di emulator Android, buka beranda, lalu izinkan lokasi.
   Header harus menampilkan kecamatan dan jalan sesuai posisi emulator.
3. Matikan lokasi HP, buka ulang beranda: header harus menampilkan alamat
   tersimpan dari kunjungan sebelumnya.
4. Tulis "Jl. Tukad Yeh Aya No. 42" di peta laporan, cek koordinatnya
   cocok dengan nama jalannya.

## Catatan

- Shortcut: alamat tersimpan hanya di perangkat. Kalau alamat ini perlu
  ikut ke akun (sync antar HP), butuh kolom `alamat` di `profiles` dan
  update dari aplikasi.
- Shortcut: `parseAlamatRingkas` memakai `address.town` untuk kecamatan.
  Nominatim kadang menulis "Denpasar" (kota) di `town`, jadi kode melompat
  ke `city_district`, `suburb`, lalu `village`. Kalau data OSM berubah,
  nama borough bisa tidak sama dengan daftar borough di panel admin.
- Permission lokasi sudah ada di `AndroidManifest.xml`
  (`ACCESS_FINE_LOCATION`) dan `Info.plist`
  (`NSLocationWhenInUseUsageDescription`), jadi tidak perlu menambah.
- Panel admin masih memakai `boroughDariTitik` (pemetaan kasar per kuadran).
  Beranda memakai Nominatim. Keduanya bisa berbeda untuk titik yang sama.
