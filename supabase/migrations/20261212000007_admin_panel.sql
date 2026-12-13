-- =====================================================================
-- Saber backend - 007: Dukungan panel admin web               (T33-T35)
-- Jalankan setelah 006. Isi:
--   1. invite_codes: wilayah penugasan, kuota, jumlah terpakai, status
--   2. reports: petugas_id (penugasan petugas dari panel admin)
--   3. fungsi: pakai_kode_undangan (kuota), buat_kode_undangan (wilayah+kuota),
--      tugaskan_petugas
--   4. hak akses admin untuk mengubah dan menghapus kode undangan
-- =====================================================================

-- ---------- kolom baru invite_codes ----------
alter table public.invite_codes
    add column if not exists wilayah text,
    add column if not exists kuota integer not null default 1,
    add column if not exists terpakai integer not null default 0,
    add column if not exists status text not null default 'aktif';

-- ---------- kolom baru reports: petugas yang ditugaskan ----------
alter table public.reports
    add column if not exists petugas_id uuid references public.profiles (id);

-- View perlu dibuat ulang supaya kolom petugas_id ikut terbawa.
drop view if exists public.laporan_dengan_status;

create view public.laporan_dengan_status
with (security_invoker = true) as
select r.*, public.hitung_terlambat (r.status, r.dibuat_pada) as terlambat
from public.reports r;

revoke all on public.laporan_dengan_status from anon, authenticated;

grant select on public.laporan_dengan_status to authenticated;

-- ---------- hak akses kode undangan untuk admin ----------
grant update,
delete on public.invite_codes to authenticated;

drop policy if exists kode_ubah_admin on public.invite_codes;

create policy kode_ubah_admin
    on public.invite_codes
    for update
    to authenticated
    using ((select public.app_role ()) = 'admin')
    with check ((select public.app_role ()) = 'admin');

drop policy if exists kode_hapus_admin on public.invite_codes;

create policy kode_hapus_admin
    on public.invite_codes
    for delete
    to authenticated
    using ((select public.app_role ()) = 'admin');

-- ---------- fungsi: pakai kode undangan (dengan kuota) ----------
create or replace function public.pakai_kode_undangan(p_kode text) returns void
language plpgsql security definer set search_path = public as $$
declare
  v_uid  uuid := auth.uid();
  v_kode public.invite_codes;
begin
  if v_uid is null then
    raise exception 'Harus login' using errcode = 'SB010';
  end if;
  if (select role from public.profiles where id = v_uid) is distinct from 'warga' then
    raise exception 'Akun ini sudah bukan warga' using errcode = 'SB014';
  end if;

  select * into v_kode
  from public.invite_codes
  where kode = upper(trim(p_kode)) for update; -- kunci baris: cegah dipakai dua orang

  if not found then
    raise exception 'Kode undangan tidak valid' using errcode = 'SB011';
  elsif v_kode.status <> 'aktif' then
    raise exception 'Kode undangan sudah dicabut' using errcode = 'SB012';
  elsif v_kode.terpakai >= v_kode.kuota then
    raise exception 'Kode undangan sudah penuh' using errcode = 'SB012';
  elsif v_kode.berlaku_sampai < now() then
    raise exception 'Kode undangan sudah kedaluwarsa' using errcode = 'SB013';
  end if;

  update public.invite_codes
     set terpakai = terpakai + 1,
         dipakai_oleh = coalesce(dipakai_oleh, v_uid),
         dipakai_pada = coalesce(dipakai_pada, now())
   where kode = v_kode.kode;
  update public.profiles set role = 'petugas' where id = v_uid;
end $$;

-- ---------- fungsi: admin membuat kode (wilayah + kuota) ----------
drop function if exists public.buat_kode_undangan (integer);

create or replace function public.buat_kode_undangan(
  p_wilayah text default null,
  p_kuota integer default 1,
  p_berlaku_jam integer default 168
) returns text
language plpgsql security definer set search_path = public as $$
declare v_kode text;
begin
  if (select public.app_role ()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = 'SB020';
  end if;
  v_kode := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
  insert into public.invite_codes (kode, dibuat_oleh, berlaku_sampai, wilayah, kuota)
  values (v_kode, auth.uid(), now() + make_interval(hours => p_berlaku_jam), p_wilayah, greatest(p_kuota, 1));
  return v_kode;
end $$;

-- ---------- fungsi: admin menugaskan petugas ke laporan ----------
create or replace function public.tugaskan_petugas(
  p_laporan uuid,
  p_petugas uuid
) returns void
language plpgsql security definer set search_path = public as $$
begin
  if (select public.app_role ()) not in ('petugas', 'admin') then
    raise exception 'Hanya petugas atau admin' using errcode = 'SB020';
  end if;
  if not exists (select 1 from public.reports where id = p_laporan) then
    raise exception 'Laporan tidak ditemukan' using errcode = 'SB021';
  end if;
  update public.reports set petugas_id = p_petugas where id = p_laporan;
end $$;

revoke
execute on function public.pakai_kode_undangan (text),
public.buat_kode_undangan (text, integer, integer),
public.tugaskan_petugas (uuid, uuid)
from public, anon;

grant
execute on function public.pakai_kode_undangan (text),
public.buat_kode_undangan (text, integer, integer),
public.tugaskan_petugas (uuid, uuid)
to authenticated;
