-- =====================================================================
-- Saber backend - 004: Hak akses (RLS) per peran              (T11)
-- Dua lapis: (1) hak kolom (GRANT) membatasi KOLOM yang boleh diubah,
--            (2) policy RLS membatasi BARIS.
-- =====================================================================

alter table public.profiles enable row level security;

alter table public.reports enable row level security;

alter table public.report_status_log enable row level security;

alter table public.status_transisi enable row level security;

-- ---------- hak tabel/kolom ----------
revoke all on public.profiles,
public.reports,
public.report_status_log,
public.status_transisi,
public.laporan_dengan_status
from anon, authenticated;

grant
select on public.profiles, public.reports, public.report_status_log, public.status_transisi, public.laporan_dengan_status to authenticated;

-- profil: user hanya boleh ubah nama (role & poin TIDAK bisa dari aplikasi)
grant update (nama) on public.profiles to authenticated;

-- laporan: kolom yang boleh diisi saat membuat laporan.
-- pelapor_id (auth.uid()), status, dibuat_pada, poin_diberikan diisi default server.
grant
insert (
        foto_path,
        keterangan,
        alamat,
        jenis_sampah,
        latitude,
        longitude,
        akurasi_m,
        ai_label,
        ai_skor
    ) on public.reports to authenticated;

-- laporan: hanya kolom status yang bisa diubah (dan hanya oleh petugas/admin, lihat policy)
grant update (status) on public.reports to authenticated;

-- ---------- policy: profiles ----------
create policy profiles_baca_sendiri on public.profiles for
select to authenticated using (id = auth.uid ());

create policy profiles_baca_staf on public.profiles for
select to authenticated using (
        (
            select public.app_role ()
        ) in ('petugas', 'admin')
    );

create policy profiles_ubah_sendiri on public.profiles for
update to authenticated using (id = auth.uid ())
with
    check (id = auth.uid ());

-- ---------- policy: reports ----------
-- Warga: tambah dan baca laporan sendiri.
create policy reports_tambah_sendiri on public.reports for
insert
    to authenticated
with
    check (pelapor_id = auth.uid ());

create policy reports_baca on public.reports for
select to authenticated using (
        pelapor_id = auth.uid ()
        or (
            select public.app_role ()
        ) in ('petugas', 'admin')
    );

-- Petugas/admin: ubah status.
create policy reports_ubah_status_staf on public.reports for
update to authenticated using (
    (
        select public.app_role ()
    ) in ('petugas', 'admin')
)
with
    check (
        (
            select public.app_role ()
        ) in ('petugas', 'admin')
    );

-- ---------- policy: log & aturan transisi ----------
create policy log_baca on public.report_status_log for
select to authenticated using (
        (
            select public.app_role ()
        ) in ('petugas', 'admin')
        or report_id in (
            select id
            from public.reports
            where
                pelapor_id = auth.uid ()
        )
    );

create policy transisi_baca on public.status_transisi for
select to authenticated using (true);