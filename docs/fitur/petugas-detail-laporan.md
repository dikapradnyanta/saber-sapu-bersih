# Detail Laporan dan Ubah Status Berurutan

- **Task**: T20, T21
- **Status**: Selesai
- **Branch**: `feature/petugas-ubah-status`

## Tujuan

Petugas perlu melihat detail satu laporan (foto, keterangan, lokasi, riwayat
status) lalu memverifikasi, menolak, atau mengadvance statusnya sesuai urutan
yang sah.

## Alur / Perilaku Baru

- `DetailLaporanPetugasPage` menampilkan foto, keterangan, pelapor, waktu
  lapor, koordinat, badge status, slot saran AI, dan riwayat status.
- Aksi status memakai `nextStatuses` / `canTransition` dari domain:
  Dilaporan → Diverifikasi → Diangkut → Selesai. `Ditolak` bisa terjadi di
  tahap aktif mana pun danstatusnya jadi final.
- Tombol aksi selalu menampilkan satu status tujuan berikutnya yang valid,
  labelnya "Verifikasi", "Tandai Diangkut", atau "Tandai Selesai".
- Menolak laporan memunculkan dialog dengan alasan wajib diisi; alasannya
  disimpan sebagai catatan.
- Pesan error dari server ditampilkan dalam Bahasa Indonesia.

## Perubahan Backend

`SaberRepository.ubahStatus` kini menerima parameter opsional `catatan`.
Tidak ada perubahan skema atau RLS.

## Cara Menguji

1. `flutter test test/features/detail_laporan_petugas_test.dart`
2. `flutter test test/domain/report_status_test.dart`

## Catatan

- Perbaikan saat merge: `TextEditingController` pada dialog tolak sempat di
  dispose sebelum dialog selesai, area konten dipindah ke
  `SingleChildScrollView` supaya seluruh isi terbaca di layar kecil, dan baris
  tombol aksi dipindah ke `bottomNavigationBar` Scaffold supaya tidak tertutup
  Snackbar dan tetap terjangkau.
- `catatan` belum disimpan di repository in-memory; pencatatannya dibiarkan
  untuk tahap Supabase.
