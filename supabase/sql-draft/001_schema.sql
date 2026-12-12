-- =====================================================================
-- Saber backend - 001: Skema dasar + fungsi domain          (T08)
-- Jalankan pertama. Urutan file: 001 -> 002 -> 003 -> 004 -> 005 -> 006
-- =====================================================================

create type public.user_role as enum ('warga', 'petugas', 'admin');

-- ---------- profiles ----------
create table public.profiles (
    id uuid primary key references auth.users (id) on delete cascade,
    nama text not null default '',
    role public.user_role not null default 'warga',
    poin integer not null default 0 check (poin >= 0), -- hanya diubah trigger (T25)
    dibuat_pada timestamptz not null default now()
);

-- ---------- reports ----------
create table public.reports (
    id uuid primary key default gen_random_uuid (),
    pelapor_id uuid not null default auth.uid () references public.profiles (id) on delete cascade,
    foto_path text not null, -- path di bucket 'laporan': {user_id}/{nama_file}
    keterangan text,
    alamat text,
    jenis_sampah text check (
        jenis_sampah in (
            'Rumah Tangga',
            'Plastik & Kemasan',
            'Puing Bangunan',
            'Campuran Liar'
        )
    ),
    latitude double precision not null check (latitude between -90 and 90),
    longitude double precision not null check (
        longitude between -180 and 180
    ),
    akurasi_m double precision,
    status text not null default 'Dilaporkan' check (
        status in (
            'Dilaporkan',
            'Diverifikasi',
            'Diangkut',
            'Selesai',
            'Ditolak'
        )
    ),
    ai_label text,
    ai_skor double precision check (ai_skor between 0 and 1),
    poin_diberikan boolean not null default false, -- penjaga agar poin hanya sekali
    dibuat_pada timestamptz not null default now(), -- status Terlambat dihitung dari kolom ini
    diperbarui_pada timestamptz not null default now(),
    selesai_pada timestamptz -- diisi otomatis oleh trigger saat status menjadi 'Selesai'
);

create index reports_pelapor_idx on public.reports (pelapor_id);

create index reports_dibuat_idx on public.reports (dibuat_pada desc);

create index reports_lokasi_idx on public.reports (latitude, longitude);

-- ---------- urutan status yang boleh (satu-satunya sumber aturan di server) ----------
-- Samakan dengan canTransition di Dart (T21).
create table public.status_transisi (
    dari text not null,
    ke text not null,
    primary key (dari, ke)
);

insert into
    public.status_transisi (dari, ke)
values ('Dilaporkan', 'Diverifikasi'),
    ('Dilaporkan', 'Ditolak'),
    ('Diverifikasi', 'Diangkut'),
    ('Diverifikasi', 'Ditolak'),
    ('Diangkut', 'Selesai'),
    ('Diangkut', 'Ditolak');

-- ---------- log perubahan status ----------
create table public.report_status_log (
    id bigint generated always as identity primary key,
    report_id uuid not null references public.reports (id) on delete cascade,
    status_lama text,
    status_baru text not null,
    diubah_oleh uuid,
    diubah_pada timestamptz not null default now()
);

create index report_status_log_report_idx on public.report_status_log (report_id, diubah_pada);

-- ---------- fungsi domain (sama dengan Dart: R = 6.371.000 m) ----------
create or replace function public.haversine_m(
  lat1 double precision, lon1 double precision,
  lat2 double precision, lon2 double precision
) returns double precision
language sql immutable parallel safe as $$
  select 2 * 6371000.0 * asin(least(1.0, sqrt(
    power(sin(radians(lat2 - lat1) / 2), 2) +
    cos(radians(lat1)) * cos(radians(lat2)) * power(sin(radians(lon2 - lon1) / 2), 2)
  )))
$$;

-- Terlambat: 48 jam sejak dibuat. Ditolak tidak ditandai.
-- ASUMSI: Selesai juga tidak ditandai (sudah beres). Ubah di sini bila aturan Dart berbeda.
create or replace function public.hitung_terlambat(
  p_status text, p_dibuat_pada timestamptz, p_sekarang timestamptz default now()
) returns boolean
language sql immutable as $$
  select p_status not in ('Ditolak', 'Selesai')
     and p_sekarang - p_dibuat_pada >= interval '48 hours'
$$;

-- View untuk app: laporan + kolom terlambat (tetap tunduk pada RLS pemanggil)
create or replace view public.laporan_dengan_status
with (security_invoker = true) as
select r.*, public.hitung_terlambat (r.status, r.dibuat_pada) as terlambat
from public.reports r;

-- Peran pengguna saat ini. SECURITY DEFINER agar policy RLS tidak rekursif.
create or replace function public.app_role() returns public.user_role
language sql stable security definer set search_path = public as $$
  select role from public.profiles where id = auth.uid()
$$;

revoke execute on function public.app_role () from public, anon;

grant execute on function public.app_role () to authenticated;