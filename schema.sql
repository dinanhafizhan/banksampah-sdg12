-- Skema Tabel & Keamanan RLS untuk Studi Kasus SDG 12: Bank Sampah Pribadi
-- Tabel: setoran_sampah

begin;

create table if not exists public.setoran_sampah (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid()
    references auth.users(id) on delete cascade,
  jenis_sampah text not null
    check (char_length(btrim(jenis_sampah)) between 1 and 100),
  berat_kg double precision not null
    check (berat_kg > 0),
  catatan text
    check (catatan is null or char_length(btrim(catatan)) <= 2000),
  tanggal date not null default current_date,
  created_at timestamptz not null default now()
);

create index if not exists setoran_sampah_user_id_idx
  on public.setoran_sampah (user_id);

alter table public.setoran_sampah enable row level security;

revoke all on public.setoran_sampah from public, anon, authenticated;

grant select, delete on public.setoran_sampah to authenticated;
grant insert (jenis_sampah, berat_kg, catatan, tanggal),
      update (jenis_sampah, berat_kg, catatan, tanggal)
  on public.setoran_sampah to authenticated;

create policy setoran_sampah_baca on public.setoran_sampah
  for select to authenticated
  using ((select auth.uid()) = user_id);

create policy setoran_sampah_tambah on public.setoran_sampah
  for insert to authenticated
  with check ((select auth.uid()) = user_id);

create policy setoran_sampah_ubah on public.setoran_sampah
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy setoran_sampah_hapus on public.setoran_sampah
  for delete to authenticated
  using ((select auth.uid()) = user_id);

commit;
