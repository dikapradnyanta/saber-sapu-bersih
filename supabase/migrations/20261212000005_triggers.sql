-- =====================================================================
-- Saber backend - 005: Trigger duplikat, status, log, poin
--                                                  (T16, T22, T25)
-- Kode error khusus (muncul di field `code` error PostgREST/Supabase):
--   SB001 = laporan duplikat        SB002 = loncat/transisi status tidak valid
-- =====================================================================

-- ---------- T16: tolak laporan duplikat (radius 50 m, 24 jam) ----------
-- Semua status (termasuk Ditolak & Selesai) ikut dihitung sebagai pembanding,
-- sama dengan aturan di Dart (lib/domain/duplicate.dart).
create or replace function public.trg_cek_duplikat() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  v_id    uuid;
  v_jarak double precision;
begin
  -- serialisasi supaya dua laporan kembar yang masuk bersamaan tidak lolos keduanya
  perform pg_advisory_xact_lock(hashtext('saber_cek_duplikat'));

  select r.id, public.haversine_m(new.latitude, new.longitude, r.latitude, r.longitude)
    into v_id, v_jarak
  from public.reports r
  where r.dibuat_pada between new.dibuat_pada - interval '24 hours' and new.dibuat_pada
    and public.haversine_m(new.latitude, new.longitude, r.latitude, r.longitude) <= 50
  order by 2
  limit 1;

  if found then
    raise exception 'Laporan duplikat: sudah ada laporan sekitar % m dari titik ini dalam 24 jam terakhir',
      round(v_jarak::numeric)
      using errcode = 'SB001', hint = v_id::text;
  end if;
  return new;
end $$;

create trigger trg_cek_duplikat
  before insert on public.reports
  for each row execute function public.trg_cek_duplikat();

-- ---------- T22: tolak loncat status ----------
-- Nama diawali 01/02 supaya urutan eksekusi (alfabet) pasti: validasi dulu, baru poin.
create or replace function public.trg_01_validasi_status() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.status is distinct from old.status then
    if not exists (select 1 from public.status_transisi where dari = old.status and ke = new.status) then
      raise exception 'Transisi status tidak valid: % -> %', old.status, new.status
        using errcode = 'SB002';
    end if;
    if new.status = 'Selesai' and old.status is distinct from 'Selesai' then
      new.selesai_pada := now();
    end if;
  end if;
  new.diperbarui_pada := now();
  return new;
end $$;

create trigger trg_01_validasi_status
  before update of status on public.reports
  for each row execute function public.trg_01_validasi_status();

-- ---------- T25: +10 poin saat Selesai, hanya sekali per laporan ----------
create or replace function public.trg_02_poin() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.status = 'Selesai'
     and old.status is distinct from 'Selesai'
     and not old.poin_diberikan then
    update public.profiles set poin = poin + 10 where id = new.pelapor_id;
    new.poin_diberikan := true;
  end if;
  return new;
end $$;

create trigger trg_02_poin
  before update of status on public.reports
  for each row execute function public.trg_02_poin();

-- ---------- T22: catat ke report_status_log ----------
create or replace function public.trg_catat_log() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'INSERT' then
    insert into public.report_status_log (report_id, status_lama, status_baru, diubah_oleh)
    values (new.id, null, new.status, auth.uid());
  elsif new.status is distinct from old.status then
    insert into public.report_status_log (report_id, status_lama, status_baru, diubah_oleh)
    values (new.id, old.status, new.status, auth.uid());
  end if;
  return null;
end $$;

create trigger trg_log_insert
  after insert on public.reports
  for each row execute function public.trg_catat_log();

create trigger trg_log_update
  after update of status on public.reports
  for each row execute function public.trg_catat_log();

-- ---------- Bonus untuk T26 (papan peringkat, Krysna) ----------
-- View ini berjalan dengan hak pemilik sehingga semua pengguna bisa melihat
-- peringkat, tanpa membuka tabel profiles. Hanya nama dan poin yang terbuka.
create view public.papan_peringkat as
select id, nama, poin, rank() over (
        order by poin desc
    ) as peringkat
from public.profiles
where
    role = 'warga';

revoke all on public.papan_peringkat from anon, authenticated;

grant select on public.papan_peringkat to authenticated;