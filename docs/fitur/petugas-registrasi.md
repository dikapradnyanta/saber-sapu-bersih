# Registrasi petugas dan notifikasi

- **Task**: T30, T31, T32
- **Status**: Dikerjakan
- **Branch**: `feature/ui-warga`

## Tujuan

Warga yang mau jadi petugas sebelumnya tidak punya jalan masuk. Sekarang ada dua
jalur: kode undangan dari admin, atau formulir pengajuan yang diverifikasi admin.
Pengguna juga bisa melihat status pengajuannya dan notifikasi dalam aplikasi.

## Alur / Perilaku Baru

| Layar | Rute | Isi |
| :---- | :---- | :---- |
| Aktivasi Petugas | `/aktivasi-petugas` | Dua tab: Kode Undangan dan Ajukan Formulir |
| Status Verifikasi | `/status-verifikasi` | Status pengajuan, tahap verifikasi, dan catatan admin |
| Notifikasi | `/notifikasi` | Perubahan status laporan, poin, peringkat, dan pengajuan |

Alurnya:

1. Di layar auth, "Gunakan kode undangan petugas" membuka `/aktivasi-petugas`
   pada tab Kode Undangan.
2. Di layar pilih peran, memilih Petugas lalu menekan "Aktifkan sebagai Petugas"
   juga membuka `/aktivasi-petugas`.
3. Tab Kode Undangan memakai aturan `lib/domain/invite_code.dart`. Tab Ajukan
   Formulir menolak isian kosong dengan pesan per field.
4. Pengajuan yang terkirim langsung berstatus Menunggu dan dibuka di
   `/status-verifikasi`. Selama menunggu, akun tetap berperan warga.
5. Notifikasi diambil dari `SaberRepository.daftarNotifikasi`, dikelompokkan per
   periode (hari ini, minggu ini, lebih lama), dan bisa ditandai sudah dibaca
   lewat `tandaiNotifikasiDibaca`.
6. Kode undangan hanya bisa dipakai satu akun. Kode yang dipakai, kedaluwarsa,
   atau tidak dikenal ditolak dengan pesan yang sama supaya kode tidak bisa
   ditebak.

## Perubahan Backend

Tidak ada. `supabase/` tetap kosong.

`SaberRepository` bertambah lima method: `ajukanPetugas`, `pengajuanPetugas`,
`pakaiKodeUndangan`, `daftarNotifikasi`, dan `tandaiNotifikasiDibaca`.
Semuanya diimplementasikan di `FakeSaberRepository` (in-memory) sampai backend
Supabase aktif.

## Cara Menguji

1. `flutter test` dan `flutter analyze`.
2. `flutter run`, pilih peran Petugas, isi formulir di tab Ajukan Formulir, dan
   cek layar status verifikasi muncul.
3. Di mode demo, kode undangan yang masih berlaku adalah `SB2026` dan yang
   kedaluwarsa `SB2025`.

## Tangkapan Layar

- [Aktivasi petugas, tab Kode Undangan](../screenshot/aktivasi-petugas-kode.png)
- [Aktivasi petugas, tab Ajukan Formulir](../screenshot/aktivasi-petugas-formulir.png)
- [Status verifikasi pengajuan](../screenshot/status-verifikasi.png)
- [Daftar notifikasi](../screenshot/notifikasi.png)

## Catatan

- Id pengguna masih `warga-1` seperti di layar lain, karena belum ada session
  Supabase.
- Perubahan peran terjadi di lapisan repository (meniru fungsi database),
  bukan di aplikasi, sesuai aturan bahwa peran hanya diubah server.
- Dokumen yang dipilih disimpan sebagai path lokal. Belum diunggah ke bucket
  Storage, jadi belum ada pratinjau.
- Notifikasi belum realtime. Setelah backend aktif, daftar notifikasi
  digantikan langganan realtime Supabase.
