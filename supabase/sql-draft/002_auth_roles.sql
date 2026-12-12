-- =====================================================================
-- Saber backend - 002: Auth dan peran                        (T09)
-- Prinsip: akun baru SELALU 'warga'. Peran naik hanya lewat fungsi
-- database (kode undangan / persetujuan admin, lihat 006), tidak pernah
-- dari aplikasi.
-- =====================================================================

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, nama, role)
  values (
    new.id,
    coalesce(nullif(new.raw_user_meta_data ->> 'nama', ''), split_part(coalesce(new.email, ''), '@', 1)),
    'warga'
  )
  on conflict (id) do nothing;
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Isi profil untuk akun yang sudah ada sebelum trigger dipasang
insert into
    public.profiles (id, nama)
select u.id, split_part (coalesce(u.email, ''), '@', 1)
from auth.users u on conflict (id) do nothing;