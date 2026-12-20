-- ChiliCare AI · Supabase setup. Paste everything into Supabase → SQL Editor → Run (once).

-- 1. Tables ----------------------------------------------------------------
create table if not exists public.profiles (
  user_id  uuid primary key default auth.uid() references auth.users on delete cascade,
  set      jsonb,
  blocks   jsonb,
  set_at   bigint,
  name     text,
  email    text
);

create table if not exists public.scans (
  user_id  uuid not null default auth.uid() references auth.users on delete cascade,
  id       text not null,
  t        bigint,
  block    text,
  src      text,
  model    text,
  note     text,
  pending  boolean default false,
  seed     bigint,
  mix      jsonb,
  pt       int,
  vw       real,
  vh       real,
  leaf     real,
  dets     jsonb,
  outline  jsonb,
  thumb    text,
  photo    text,
  at       bigint,
  dev      text,
  primary key (user_id, id)
);

create table if not exists public.devices (
  user_id   uuid not null default auth.uid() references auth.users on delete cascade,
  id        text not null,
  name      text,
  last_seen bigint,
  primary key (user_id, id)
);

-- 2. Each user can only see and change their own rows ----------------------
alter table public.profiles enable row level security;
alter table public.scans    enable row level security;
alter table public.devices  enable row level security;

drop policy if exists "own profile" on public.profiles;
create policy "own profile" on public.profiles for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own scans" on public.scans;
create policy "own scans" on public.scans for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "own devices" on public.devices;
create policy "own devices" on public.devices for all
  using (auth.uid() = user_id) with check (auth.uid() = user_id);

-- 3. Live updates between devices -----------------------------------------
alter table public.scans replica identity full;
do $$ begin
  alter publication supabase_realtime add table public.scans;
exception when duplicate_object then null; end $$;

-- 4. Private photo bucket: photos/<user id>/<scan id>.jpg -------------------
insert into storage.buckets (id, name, public)
values ('photos', 'photos', false)
on conflict (id) do nothing;

drop policy if exists "own photos read"   on storage.objects;
drop policy if exists "own photos insert" on storage.objects;
drop policy if exists "own photos update" on storage.objects;
drop policy if exists "own photos delete" on storage.objects;

create policy "own photos read" on storage.objects for select to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own photos insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own photos update" on storage.objects for update to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "own photos delete" on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and (storage.foldername(name))[1] = auth.uid()::text);
