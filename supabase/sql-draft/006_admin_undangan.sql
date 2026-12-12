-- =====================================================================
-- Saber backend - 006: Pengajuan petugas, kode undangan, ringkasan admin
--                                                          (T27, T28)
-- Kode error: SB010 belum login, SB011 kode tidak valid, SB012 sudah dipakai,
--             SB013 kedaluwarsa, SB014 akun bukan warga, SB020 bukan admin,
--             SB021 pengajuan sudah diproses
-- =====================================================================

-- ---------- tabel ----------
create table public.petugas_applications (
    id uuid primary key default gen_random_uuid (),
    user_id uuid not null default auth.uid () references public.profiles (id) on delete cascade,
    nama_lengkap text not null,
    instansi text not null,
    no_hp text not null,
    no_identitas text not null,
    dokumen_path text, -- bucket 'dokumen_petugas': {user_id}/{nama_file}
    wilayah text,
    alasan text,
    status text not null default 'Menunggu' check (
        status in (
            'Menunggu',
            'Disetujui',
            'Ditolak'
        )
    ),
    catatan_admin text,
    diproses_oleh uuid references public.profiles (id),
    diproses_pada timestamptz,
    dibuat_pada timestamptz not null default now()
);
-- satu pengajuan aktif per orang
create unique index petugas_applications_satu_menunggu on public.petugas_applications (user_id)
where
    status = 'Menunggu';

create table public.invite_codes (
    kode text primary key check (kode = upper(kode)),
    dibuat_oleh uuid references public.profiles (id),
    berlaku_sampai timestamptz not null,
    dipakai_oleh uuid references public.profiles (id),
    dipakai_pada timestamptz,
    dibuat_pada timestamptz not null default now()
);

-- ---------- hak akses ----------
alter table public.petugas_applications enable row level security;

alter table public.invite_codes enable row level security;

revoke all on public.petugas_applications,
public.invite_codes
from anon, authenticated;

grant
select on public.petugas_applications, public.invite_codes to authenticated;

grant
insert (
        nama_lengkap,
        instansi,
        no_hp,
        no_identitas,
        dokumen_path,
        wilayah,
        alasan
    ) on public.petugas_applications to authenticated;

create policy pengajuan_tambah_sendiri on public.petugas_applications for
insert
    to authenticated
with
    check (
        user_id = auth.uid ()
        and (
            select public.app_role ()
        ) = 'warga'
    );

create policy pengajuan_baca on public.petugas_applications for
select to authenticated using (
        user_id = auth.uid ()
        or (
            select public.app_role ()
        ) = 'admin'
    );

-- kode undangan hanya terlihat oleh admin; dicek/dipakai lewat fungsi
create policy kode_baca_admin on public.invite_codes for
select to authenticated using (
        (
            select public.app_role ()
        ) = 'admin'
    );

-- ---------- fungsi: pakai kode undangan (jalur petugas, T30) ----------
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

  select * into v_kode from public.invite_codes
  where kode = upper(trim(p_kode)) for update;       -- kunci baris: cegah dipakai dua orang

  if not found then
    raise exception 'Kode undangan tidak valid' using errcode = 'SB011';
  elsif v_kode.dipakai_oleh is not null then
    raise exception 'Kode undangan sudah dipakai' using errcode = 'SB012';
  elsif v_kode.berlaku_sampai < now() then
    raise exception 'Kode undangan sudah kedaluwarsa' using errcode = 'SB013';
  end if;

  update public.invite_codes set dipakai_oleh = v_uid, dipakai_pada = now() where kode = v_kode.kode;
  update public.profiles set role = 'petugas' where id = v_uid;
end $$;

-- ---------- fungsi: admin membuat kode sekali pakai (T34) ----------
create or replace function public.buat_kode_undangan(p_berlaku_jam integer default 168) returns text
language plpgsql security definer set search_path = public as $$
declare v_kode text;
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = 'SB020';
  end if;
  v_kode := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
  insert into public.invite_codes (kode, dibuat_oleh, berlaku_sampai)
  values (v_kode, auth.uid(), now() + make_interval(hours => p_berlaku_jam));
  return v_kode;
end $$;

-- ---------- fungsi: admin setujui / tolak pengajuan (T35) ----------
create or replace function public.setujui_pengajuan(p_id uuid, p_catatan text default null) returns void
language plpgsql security definer set search_path = public as $$
declare v_app public.petugas_applications;
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = 'SB020';
  end if;
  select * into v_app from public.petugas_applications where id = p_id for update;
  if not found or v_app.status <> 'Menunggu' then
    raise exception 'Pengajuan tidak ditemukan atau sudah diproses' using errcode = 'SB021';
  end if;
  update public.petugas_applications
     set status = 'Disetujui', catatan_admin = p_catatan,
         diproses_oleh = auth.uid(), diproses_pada = now()
   where id = p_id;
  update public.profiles set role = 'petugas' where id = v_app.user_id and role = 'warga';
end $$;

create or replace function public.tolak_pengajuan(p_id uuid, p_catatan text default null) returns void
language plpgsql security definer set search_path = public as $$
declare v_app public.petugas_applications;
begin
  if (select public.app_role()) is distinct from 'admin' then
    raise exception 'Hanya admin' using errcode = 'SB020';
  end if;
  select * into v_app from public.petugas_applications where id = p_id for update;
  if not found or v_app.status <> 'Menunggu' then
    raise exception 'Pengajuan tidak ditemukan atau sudah diproses' using errcode = 'SB021';
  end if;
  update public.petugas_applications
     set status = 'Ditolak', catatan_admin = p_catatan,
         diproses_oleh = auth.uid(), diproses_pada = now()
   where id = p_id;
end $$;

revoke
execute on function public.pakai_kode_undangan (text),
public.buat_kode_undangan (integer),
public.setujui_pengajuan (uuid, text),
public.tolak_pengajuan (uuid, text)
from public, anon;

grant
execute on function public.pakai_kode_undangan (text),
public.buat_kode_undangan (integer),
public.setujui_pengajuan (uuid, text),
public.tolak_pengajuan (uuid, text) to authenticated;

-- ---------- view ringkasan_admin (T33) ----------
-- ASUMSI definisi 'kontributor' = warga yang pernah mengirim minimal 1 laporan.
-- Ubah di sini bila hasil konfirmasi T04 berbeda.
-- Hanya admin yang mendapat baris; selain admin hasilnya kosong.
create view public.ringkasan_admin as
select (
        select count(*)
        from public.profiles
        where
            role = 'petugas'
    ) as jumlah_petugas,
    (
        select count(distinct pelapor_id)
        from public.reports
    ) as jumlah_kontributor,
    (
        select count(*)
        from public.petugas_applications
        where
            status = 'Menunggu'
    ) as pengajuan_menunggu
where
    public.app_role () = 'admin';

revoke all on public.ringkasan_admin from anon, authenticated;

grant select on public.ringkasan_admin to authenticated;

-- ---------- bucket dokumen pengajuan (T31) ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('dokumen_petugas', 'dokumen_petugas', false, 5242880,
        array['image/jpeg', 'image/png', 'image/webp', 'application/pdf'])
on conflict (id) do update set public = false;

create policy dokumen_upload_sendiri on storage.objects
  for insert to authenticated
  with check (bucket_id = 'dokumen_petugas' and (storage.foldername(name))[1] = auth.uid()::text);

create policy dokumen_baca on storage.objects
  for select to authenticated
  using (bucket_id = 'dokumen_petugas'
         and ((storage.foldername(name))[1] = auth.uid()::text or public.app_role() = 'admin'));

-- ---------- realtime untuk pemberitahuan hasil pengajuan (T32) ----------
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables
                     where pubname = 'supabase_realtime' and tablename = 'petugas_applications') then
    alter publication supabase_realtime add table public.petugas_applications;

end if;

end $$;

-- ---------- kode demo untuk T30 (sekali pakai) -- HAPUS setelah demo ----------
insert into
    public.invite_codes (kode, berlaku_sampai)
values (
        'SB2026',
        now() + interval '30 days'
    ) on conflict (kode) do nothing;