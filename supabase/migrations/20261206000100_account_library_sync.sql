-- Private, per-account sync documents; audio files never leave the device.
create table if not exists public.musify_account_library (
  owner_id uuid primary key references auth.users(id) on delete cascade,
  revision bigint not null default 1 check (revision > 0),
  document jsonb not null check (jsonb_typeof(document) = 'object' and pg_column_size(document) < 4194304),
  updated_at timestamptz not null default now()
);
create table if not exists public.musify_account_downloads (
  owner_id uuid not null references auth.users(id) on delete cascade,
  device_id text not null check (device_id ~ '^[a-f0-9]{32}$'),
  songs jsonb not null default '[]'::jsonb check (jsonb_typeof(songs) = 'array' and jsonb_array_length(songs) <= 5000 and pg_column_size(songs) < 1048576),
  updated_at timestamptz not null default now(),
  primary key (owner_id, device_id)
);
alter table public.musify_account_library enable row level security;
alter table public.musify_account_downloads enable row level security;
revoke all on public.musify_account_library, public.musify_account_downloads from public, anon, authenticated;
grant select, insert, update on public.musify_account_library, public.musify_account_downloads to authenticated;
create policy "own library select" on public.musify_account_library for select to authenticated using ((select auth.uid()) = owner_id);
create policy "own library insert" on public.musify_account_library for insert to authenticated with check ((select auth.uid()) = owner_id);
create policy "own library update" on public.musify_account_library for update to authenticated using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);
create policy "own downloads select" on public.musify_account_downloads for select to authenticated using ((select auth.uid()) = owner_id);
create policy "own downloads insert" on public.musify_account_downloads for insert to authenticated with check ((select auth.uid()) = owner_id);
create policy "own downloads update" on public.musify_account_downloads for update to authenticated using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);
