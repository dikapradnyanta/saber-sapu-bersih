-- =====================================================================
-- Saber backend - admin_test: Skrip uji admin & undangan (T27, T28, T30, T33-T35)
-- Jalankan SETELAH migrasi 001-006. Semua dibungkus transaksi dan di-ROLLBACK,
-- jadi tidak meninggalkan data. Hasil ada di tab Messages/NOTICE.
-- Prasyarat: buat 3 akun di Dashboard > Authentication > Users:
--     warga@saber.test, petugas@saber.test, dan admin@saber.test
-- =====================================================================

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
  v_warga uuid; v_petugas uuid; v_admin uuid;
  v_kode text; v_role public.user_role; v_app1 uuid; v_app2 uuid; n int;
begin
  reset role;
  select id into v_warga   from auth.users where email = 'warga@saber.test';
  select id into v_petugas from auth.users where email = 'petugas@saber.test';
  select id into v_admin   from auth.users where email = 'admin@saber.test';
  if v_warga is null or v_petugas is null or v_admin is null then
    raise exception 'Buat dulu akun warga@saber.test, petugas@saber.test, dan admin@saber.test';
  end if;

  update public.profiles set role = 'warga'   where id = v_warga;
  update public.profiles set role = 'petugas' where id = v_petugas;
  update public.profiles set role = 'admin'   where id = v_admin;

  ---------------- 1. ringkasan_admin & buat_kode_undangan ----------------
  perform pg_temp.as_user('warga@saber.test');

  select count(*) into n from public.ringkasan_admin;
  if n <> 0 then raise exception 'GAGAL [A1] warga melihat ringkasan_admin'; end if;
  raise notice 'LULUS [A1] ringkasan_admin kosong untuk non-admin';

  begin
    perform public.buat_kode_undangan(168);
    raise exception 'GAGAL [A2] warga bisa membuat kode undangan';
  exception when sqlstate 'SB020' then
    raise notice 'LULUS [A2] buat_kode_undangan ditolak untuk non-admin (SB020)';
  end;

  perform pg_temp.as_user('admin@saber.test');

  select count(*) into n from public.ringkasan_admin;
  if n <> 1 then raise exception 'GAGAL [A3] admin tidak melihat ringkasan_admin'; end if;
  raise notice 'LULUS [A3] admin melihat 1 baris ringkasan_admin';

  v_kode := public.buat_kode_undangan(168);
  if v_kode is null or length(v_kode) <> 8 then
    raise exception 'GAGAL [A4] format kode undangan tidak sesuai: %', v_kode;
  end if;
  raise notice 'LULUS [A4] admin membuat kode undangan (%)', v_kode;

  ---------------- 2. pengajuan petugas: tolak & setujui ----------------
  perform pg_temp.as_user('warga@saber.test');

  insert into public.petugas_applications (nama_lengkap, instansi, no_hp, no_identitas, alasan)
  values ('Warga Uji', 'DLH Kota', '08123456789', 'ID-001', 'Ingin membantu')
  returning id into v_app1;
  raise notice 'LULUS [A5] warga mengirim pengajuan petugas (Menunggu)';

  begin
    insert into public.petugas_applications (nama_lengkap, instansi, no_hp, no_identitas, alasan)
    values ('Warga Uji', 'DLH Kota', '08123456789', 'ID-001', 'Duplikat');
    raise exception 'GAGAL [A6] pengajuan Menunggu ganda lolos';
  exception when unique_violation then
    raise notice 'LULUS [A6] satu pengajuan Menunggu per user dijaga';
  end;

  begin
    perform public.setujui_pengajuan(v_app1, 'Coba');
    raise exception 'GAGAL [A7] warga bisa menyetujui pengajuan';
  exception when sqlstate 'SB020' then
    raise notice 'LULUS [A7] non-admin tidak bisa menyetujui pengajuan (SB020)';
  end;

  perform pg_temp.as_user('admin@saber.test');
  perform public.tolak_pengajuan(v_app1, 'Dokumen belum lengkap');
  raise notice 'LULUS [A8] admin menolak pengajuan';

  begin
    perform public.setujui_pengajuan(v_app1, 'Ulang');
    raise exception 'GAGAL [A9] pengajuan yang sudah diproses bisa diproses ulang';
  exception when sqlstate 'SB021' then
    raise notice 'LULUS [A9] pengajuan yang sudah diproses ditolak (SB021)';
  end;

  perform pg_temp.as_user('warga@saber.test');
  insert into public.petugas_applications (nama_lengkap, instansi, no_hp, no_identitas, alasan)
  values ('Warga Uji', 'DLH Kota', '08123456789', 'ID-001', 'Sudah lengkap')
  returning id into v_app2;

  perform pg_temp.as_user('admin@saber.test');
  perform public.setujui_pengajuan(v_app2, 'Disetujui');

  reset role;
  select role into v_role from public.profiles where id = v_warga;
  if v_role <> 'petugas' then
    raise exception 'GAGAL [A10] role warga tidak naik menjadi petugas setelah disetujui';
  end if;
  raise notice 'LULUS [A10] persetujuan admin menaikkan role menjadi petugas';

  ---------------- 3. pakai_kode_undangan (SB011-SB014) ----------------
  perform pg_temp.as_user('petugas@saber.test');
  begin
    perform public.pakai_kode_undangan(v_kode);
    raise exception 'GAGAL [A11] akun non-warga bisa memakai kode undangan';
  exception when sqlstate 'SB014' then
    raise notice 'LULUS [A11] akun non-warga ditolak memakai kode (SB014)';
  end;

  reset role;
  update public.profiles set role = 'warga' where id = v_warga;
  insert into public.invite_codes (kode, berlaku_sampai)
  values ('EXP99999', now() - interval '1 hour');

  perform pg_temp.as_user('warga@saber.test');
  begin
    perform public.pakai_kode_undangan('TIDAKADA');
    raise exception 'GAGAL [A12] kode tidak valid lolos';
  exception when sqlstate 'SB011' then
    raise notice 'LULUS [A12] kode tidak valid ditolak (SB011)';
  end;

  begin
    perform public.pakai_kode_undangan('EXP99999');
    raise exception 'GAGAL [A13] kode kedaluwarsa lolos';
  exception when sqlstate 'SB013' then
    raise notice 'LULUS [A13] kode kedaluwarsa ditolak (SB013)';
  end;

  perform public.pakai_kode_undangan(v_kode);
  reset role;
  select role into v_role from public.profiles where id = v_warga;
  if v_role <> 'petugas' then
    raise exception 'GAGAL [A14] role warga tidak naik menjadi petugas via kode undangan';
  end if;
  raise notice 'LULUS [A14] pakai_kode_undangan menaikkan role menjadi petugas';

  update public.profiles set role = 'warga' where id = v_warga;
  perform pg_temp.as_user('warga@saber.test');
  begin
    perform public.pakai_kode_undangan(v_kode);
    raise exception 'GAGAL [A15] kode yang sudah dipakai bisa dipakai ulang';
  exception when sqlstate 'SB012' then
    raise notice 'LULUS [A15] kode yang sudah dipakai ditolak (SB012)';
  end;
end $$;

rollback;
