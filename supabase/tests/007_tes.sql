-- =====================================================================
-- Saber backend - 007: Skrip uji                           (T12, T43)
-- Jalankan SETELAH 001-006. Semua dibungkus transaksi dan di-ROLLBACK,
-- jadi tidak meninggalkan data. Hasil ada di tab Messages/NOTICE.
-- Prasyarat T12: buat 2 akun di Dashboard > Authentication > Users:
--     warga@saber.test   dan   petugas@saber.test
-- =====================================================================

-- ---------- T43: tiga contoh uji (harus sama dengan unit test Dart) ----------
begin;

do $$
begin
  -- 1) 33 m / 2 jam -> duplikat (jarak <= 50 m, selisih <= 24 jam)
  assert round(public.haversine_m(-40.0, -140.0, -40.0003, -140.0)::numeric, 1) = 33.4,
    'haversine 33 m salah';
  -- 2) 111 m -> bukan duplikat (> 50 m)
  assert round(public.haversine_m(-40.0, -140.0, -40.001, -140.0)::numeric, 1) = 111.2,
    'haversine 111 m salah';
  -- 3) 48 jam -> Terlambat; 47 jam 59 menit -> belum
  assert public.hitung_terlambat('Dilaporkan', '2026-12-10 00:00+00', '2026-12-12 00:00+00') = true,
    '48 jam harus Terlambat';
  assert public.hitung_terlambat('Dilaporkan', '2026-12-10 00:00+00', '2026-12-11 23:59+00') = false,
    '47 jam 59 menit belum Terlambat';
  assert public.hitung_terlambat('Ditolak', '2026-12-01 00:00+00', '2026-12-12 00:00+00') = false,
    'Ditolak tidak ditandai';
  raise notice 'LULUS T43: 33 m = 33.4 | 111 m = 111.2 | 48 jam terlambat, 47j59m belum';
end $$;

rollback;

-- ---------- T12: uji RLS dan trigger sebagai warga dan petugas ----------
begin;

create or replace function pg_temp.as_user(p_email text) returns void
language plpgsql as $$
declare v uuid;
begin
  reset role;
  select id into v from auth.users where email = p_email;
  if v is null then raise exception 'Akun % belum dibuat di Auth', p_email; end if;
  perform set_config('request.jwt.claims',
    json_build_object('sub', v, 'role', 'authenticated')::text, true);
  set local role authenticated;
end $$;

do $$
declare
  v_warga uuid; v_petugas uuid; v_rid uuid; v_rid2 uuid; n int; v_poin0 int; v_poin1 int; v_selesai timestamptz; v_selesai2 timestamptz;
begin
  reset role;
  select id into v_warga   from auth.users where email = 'warga@saber.test';
  select id into v_petugas from auth.users where email = 'petugas@saber.test';
  if v_warga is null or v_petugas is null then
    raise exception 'Buat dulu akun warga@saber.test dan petugas@saber.test';
  end if;
  update public.profiles set role = 'petugas' where id = v_petugas;
  select poin into v_poin0 from public.profiles where id = v_warga;

  -- laporan lama (2 jam lalu) di titik terpencil agar tidak bentrok dengan data asli
  insert into public.reports (pelapor_id, foto_path, latitude, longitude, dibuat_pada)
  values (v_warga, 'seed.jpg', -40.0, -140.0, now() - interval '2 hours');

  ---------------- sebagai WARGA ----------------
  perform pg_temp.as_user('warga@saber.test');

  begin
    insert into public.reports (foto_path, latitude, longitude) values ('t/dup.jpg', -40.0003, -140.0);
    raise exception 'GAGAL [1] duplikat 33 m / 2 jam lolos';
  exception when sqlstate 'SB001' then
    raise notice 'LULUS [1] duplikat 33 m / 2 jam ditolak';
  end;

  insert into public.reports (foto_path, latitude, longitude)
  values ('t/ok.jpg', -40.001, -140.0) returning id into v_rid;
  raise notice 'LULUS [2] 111 m bukan duplikat';

  update public.reports set status = 'Diverifikasi' where id = v_rid;
  get diagnostics n = row_count;
  if n <> 0 then raise exception 'GAGAL [3] warga bisa ubah status'; end if;
  raise notice 'LULUS [3] warga tidak bisa ubah status';

  begin
    update public.profiles set role = 'admin' where id = v_warga;
    raise exception 'GAGAL [4] warga bisa ubah role sendiri';
  exception when insufficient_privilege then
    raise notice 'LULUS [4] warga tidak bisa ubah role';
  end;

  begin
    update public.profiles set poin = 999 where id = v_warga;
    raise exception 'GAGAL [5] warga bisa ubah poin sendiri';
  exception when insufficient_privilege then
    raise notice 'LULUS [5] warga tidak bisa ubah poin';
  end;

  select count(*) into n from public.reports where pelapor_id <> v_warga;
  if n <> 0 then raise exception 'GAGAL [6] warga melihat laporan orang lain'; end if;
  raise notice 'LULUS [6] warga hanya melihat laporan sendiri';

  ---------------- sebagai PETUGAS ----------------
  perform pg_temp.as_user('petugas@saber.test');

  select count(*) into n from public.reports where id = v_rid;
  if n <> 1 then raise exception 'GAGAL [7] petugas tidak melihat laporan warga'; end if;
  raise notice 'LULUS [7] petugas melihat semua laporan';

  begin
    update public.reports set status = 'Diangkut' where id = v_rid;   -- Dilaporkan -> Diangkut = loncat
    raise exception 'GAGAL [8] loncat status lolos';
  exception when sqlstate 'SB002' then
    raise notice 'LULUS [8] loncat status Dilaporkan -> Diangkut ditolak';
  end;

  update public.reports set status = 'Diverifikasi' where id = v_rid;
  update public.reports set status = 'Diangkut'     where id = v_rid;
  update public.reports set status = 'Selesai'      where id = v_rid;
  raise notice 'LULUS [9] urutan status Dilaporkan > Diverifikasi > Diangkut > Selesai';

  ---------------- cek akhir sebagai superuser ----------------
  reset role;
  select poin into v_poin1 from public.profiles where id = v_warga;
  if v_poin1 - v_poin0 <> 10 then
    raise exception 'GAGAL [10] poin bertambah %, seharusnya 10', v_poin1 - v_poin0;
  end if;
  raise notice 'LULUS [10] poin +10 saat Selesai';

  select count(*) into n from public.report_status_log where report_id = v_rid;
  if n <> 4 then raise exception 'GAGAL [11] log berisi % baris, seharusnya 4', n; end if;
  raise notice 'LULUS [11] report_status_log mencatat 4 perubahan';

  ---------------- uji tambahan (TAHAP 1b) ----------------
  -- (d) selesai_pada terisi saat status Selesai
  select selesai_pada into v_selesai from public.reports where id = v_rid;
  if v_selesai is null then
    raise exception 'GAGAL [12] selesai_pada masih null saat status Selesai';
  end if;
  raise notice 'LULUS [12] selesai_pada terisi saat Selesai (%)', v_selesai;

  -- (b) Selesai -> status apa pun ditolak dengan SB002
  perform pg_temp.as_user('petugas@saber.test');
  begin
    update public.reports set status = 'Dilaporkan' where id = v_rid;
    raise exception 'GAGAL [13] Selesai -> Dilaporkan lolos';
  exception when sqlstate 'SB002' then
    raise notice 'LULUS [13] Selesai -> status lain ditolak (SB002)';
  end;

  -- update status yang sama berulang (Selesai -> Selesai) tidak mengubah selesai_pada
  update public.reports set status = 'Selesai' where id = v_rid;
  select selesai_pada into v_selesai2 from public.reports where id = v_rid;
  if v_selesai2 is distinct from v_selesai then
    raise exception 'GAGAL [16] update status sama berulang mengubah selesai_pada';
  end if;
  raise notice 'LULUS [16] update status sama berulang tidak mengubah selesai_pada';

  -- (a) Diverifikasi -> Ditolak diizinkan
  perform pg_temp.as_user('warga@saber.test');
  insert into public.reports (foto_path, latitude, longitude)
  values ('t/tolak.jpg', -41.0, -141.0) returning id into v_rid2;

  perform pg_temp.as_user('petugas@saber.test');
  update public.reports set status = 'Diverifikasi' where id = v_rid2;
  update public.reports set status = 'Ditolak'      where id = v_rid2;
  raise notice 'LULUS [14] Diverifikasi -> Ditolak diizinkan';

  -- (c) laporan berstatus Ditolak tetap dihitung sebagai pembanding duplikat
  perform pg_temp.as_user('warga@saber.test');
  begin
    insert into public.reports (foto_path, latitude, longitude)
    values ('t/dup_ditolak.jpg', -41.0002, -141.0);
    raise exception 'GAGAL [15] duplikat terhadap laporan Ditolak lolos';
  exception when sqlstate 'SB001' then
    raise notice 'LULUS [15] laporan Ditolak tetap dihitung sebagai pembanding duplikat (SB001)';
  end;
end $$;

rollback;