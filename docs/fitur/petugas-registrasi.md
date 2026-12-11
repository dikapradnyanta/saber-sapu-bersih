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
| Kode Undangan | `/kode-undangan` | Input kode sekali pakai, validasi pakai aturan `lib/domain/invite_code.dart` |
| Formulir Pengajuan | `/pengajuan-petugas` | Nama lengkap, instansi, nomor HP, nomor identitas, dokumen, alasan |
| Status Verifikasi | `/status-verifikasi` | Status pengajuan: Menunggu, Disetujui, atau Ditolak beserta catatan admin |
| Notifikasi | `/notifikasi` | Perubahan status laporan dan status pengajuan petugas |

Alurnya:

1. Di layar auth, "Gunakan kode undangan petugas" membuka `/kode-undangan`.
2. Di layar pilih peran, memilih Petugas lalu menekan "Ajukan sebagai Petugas"
   membuka `/pengajuan-petugas`.
3. Formulir menolak isian kosong dengan pesan per field.
4. Pengajuan yang terkirim langsung berstatus Menunggu dan dibuka di
   `/status-verifikasi`. Selama menunggu, akun tetap berperan warga.
5. Notifikasi diambil dari `SaberRepository.daftarNotifikasi`, terbaru di awal.
6. Kode undangan hanya bisa dipakai satu akun. Kode yang dipakai, kedaluwarsa,
   atau tidak dikenal ditolak dengan pesan yang sama supaya kode tidak bisa
   ditebak.

## Perubahan Backend

Tidak ada. `supabase/` tetap kosong.

`SaberRepository` bertambah empat method: `ajukanPetugas`, `pengajuanPetugas`,
`pakaiKodeUndangan`, dan `daftarNotifikasi`. Semuanya diimplementasikan di
`FakeSaberRepository` (in-memory) sampai backend Supabase aktif.

## Cara Menguji

1. `flutter test` dan `flutter analyze`.
2. `flutter run`, pilih peran Petugas, isi formulir, dan cek layar status
   verifikasi muncul.
3. Di mode demo, kode undangan yang masih berlaku adalah `SB2026` dan yang
   kedaluwarsa `SB2025`.

## Catatan

- Id pengguna masih `warga-1` seperti di layar lain, karena belum ada session
  Supabase.
- Perubahan peran terjadi di lapisan repository (meniru fungsi database),
  bukan di aplikasi, sesuai aturan bahwa peran hanya diubah server.
- Dokumen yang dipilih disimpan sebagai path lokal. Belum diunggah ke bucket
  Storage, jadi belum ada pratinjau.
- Notifikasi belum realtime. Setelah backend aktif, daftar notifikasi
  digantikan langganan realtime Supabase.
