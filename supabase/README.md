Saber – Backend Supabase (tugas Kesha)
Jalankan file SQL berurutan di Supabase Dashboard > SQL Editor:
File	Task	Isi
`migrations/20261212000001_schema.sql`	T08	profiles, reports, report_status_log, status_transisi, fungsi haversine dan terlambat
`migrations/20261212000002_auth_roles.sql`	T09	trigger profil otomatis (semua akun baru = warga)
`migrations/20261212000003_storage.sql`	T10	bucket privat `laporan`
`migrations/20261212000004_rls.sql`	T11	hak kolom + RLS per peran
`migrations/20261212000005_triggers.sql`	T16, T22, T25	duplikat, tolak loncat status, log, poin, view papan_peringkat
`migrations/20261212000006_admin_undangan.sql`	T27	pengajuan petugas, kode undangan, fungsi admin, view ringkasan_admin
`migrations/20261212000007_admin_panel.sql`	T33-T35	kolom wilayah/kuota/terpakai/status pada invite_codes, petugas_id pada reports, RPC buat_kode_undangan(p_wilayah, p_kuota, p_berlaku_jam) & tugaskan_petugas
`tests/007_tes.sql`	T12, T43	skrip uji RLS, trigger, paritas (tidak meninggalkan data)
`tests/admin_test.sql`	T27, T28, T30	skrip uji alur admin, pengajuan petugas, dan kode undangan (tidak meninggalkan data)
Langkah manual di Dashboard
Authentication > Providers > Email: untuk demo, matikan "Confirm email" agar akun uji bisa langsung login.
T12 & T28 (akun uji): buat akun `warga@saber.test`, `petugas@saber.test`, dan `admin@saber.test` (Authentication > Users > Add user, centang auto-confirm). Jalankan `tests/007_tes.sql` dan `tests/admin_test.sql` di SQL Editor, lalu lihat hasil `NOTICE` pada tab **Messages** (keduanya dibungkus `ROLLBACK` sehingga tidak meninggalkan data).
T28 (akun admin): Authentication > Users > Add user (email dan sandi admin, centang auto-confirm), lalu di SQL Editor:
```sql
   update public.profiles set role = 'admin'
   where id = (select id from auth.users where email = 'EMAIL_ADMIN');
   ```
Kode demo `SB2026` dibuat manual lewat SQL Editor (tidak dimasukkan ke folder `migrations/`):
```sql
insert into public.invite_codes (kode, berlaku_sampai)
values ('SB2026', now() + interval '30 days')
on conflict (kode) do nothing;
```
Hapus kode demo `SB2026` setelah demo: `delete from public.invite_codes where kode = 'SB2026';`
Kontrak untuk Dika dan Krysna
Path foto: `{user_id}/{nama_file}.jpg` di bucket `laporan`, simpan path itu di `reports.foto_path`. Bucket privat, tampilkan dengan `createSignedUrl`.
Insert laporan cukup kirim: `foto_path, keterangan, latitude, longitude` (serta kolom opsional yang boleh dikirim: `alamat, jenis_sampah, akurasi_m, ai_label, ai_skor`). `pelapor_id`, `status`, `dibuat_pada`, `selesai_pada` diisi server.
Ubah status (petugas): `update reports set status = ...`. Hanya kolom `status` yang bisa diubah dari app.
Kode error (`error.code`): `SB001` duplikat, `SB002` loncat status, `SB010` belum login, `SB011` kode tidak valid, `SB012` kode sudah dipakai, `SB013` kode kedaluwarsa, `SB014` akun bukan warga, `SB020` bukan admin, `SB021` pengajuan sudah diproses.
Terlambat: baca dari view `laporan_dengan_status` (kolom `terlambat`), tidak disimpan di tabel.
RPC: `pakai_kode_undangan(p_kode)`, `buat_kode_undangan(p_wilayah, p_kuota, p_berlaku_jam)`, `tugaskan_petugas(p_laporan, p_petugas)`, `setujui_pengajuan(p_id, p_catatan)`, `tolak_pengajuan(p_id, p_catatan)`.
View: `papan_peringkat` (T26), `ringkasan_admin` (T33, hanya admin yang dapat baris).
Realtime: `petugas_applications` sudah masuk publikasi realtime (T32).
Aturan yang sudah diselaraskan dengan Dart
Nama status: `Dilaporkan, Diverifikasi, Diangkut, Selesai, Ditolak`.
Transisi yang diizinkan (tabel `status_transisi`): Dilaporkan→Diverifikasi/Ditolak, Diverifikasi→Diangkut/Ditolak, Diangkut→Selesai/Ditolak (sama dengan `canTransition` di Dart).
Semua status (termasuk `Ditolak` dan `Selesai`) tetap dihitung sebagai pembanding duplikat (sama dengan `lib/domain/duplicate.dart`); `Ditolak` dan `Selesai` tidak ditandai Terlambat.
"Kontributor" = pengguna yang pernah mengirim ≥ 1 laporan (asumsi untuk `ringkasan_admin`, ubah bila definisi T04 berbeda).