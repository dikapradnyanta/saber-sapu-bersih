-- =====================================================================
-- Saber backend - 003: Bucket Storage 'laporan'               (T10)
-- Bucket PRIVAT. Konvensi path: {user_id}/{nama_file}.jpg
-- Aplikasi menampilkan foto lewat signed URL (createSignedUrl).
-- =====================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('laporan', 'laporan', false, 5242880, array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do update
  set public = false,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Unggah hanya ke folder milik sendiri
create policy laporan_upload_sendiri on storage.objects
  for insert to authenticated
  with check (bucket_id = 'laporan' and (storage.foldername(name))[1] = auth.uid()::text);

-- Baca: foto sendiri; petugas/admin boleh baca semua
create policy laporan_baca on storage.objects
  for select to authenticated
  using (
    bucket_id = 'laporan'
    and ((storage.foldername(name))[1] = auth.uid()::text
         or public.app_role() in ('petugas', 'admin'))
  );
-- Sengaja tanpa policy update/delete: foto laporan tidak bisa diganti/dihapus dari aplikasi.