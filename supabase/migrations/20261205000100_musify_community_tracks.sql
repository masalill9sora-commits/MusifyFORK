create table public.musify_tracks (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 140),
  artist text not null check (char_length(btrim(artist)) between 1 and 100),
  credit_type text not null check (credit_type in ('self', 'original')),
  audio_path text not null unique check (char_length(audio_path) between 1 and 240),
  created_at timestamptz not null default now(),
  constraint own_audio_path check (split_part(audio_path, '/', 1) = owner_id::text)
);
create index musify_tracks_created_at_idx on public.musify_tracks (created_at desc);
alter table public.musify_tracks enable row level security;
grant select on public.musify_tracks to anon, authenticated;
grant insert, delete on public.musify_tracks to authenticated;
create policy "Anyone can browse published tracks" on public.musify_tracks for select to anon, authenticated using (true);
create policy "Users publish their own tracks" on public.musify_tracks for insert to authenticated with check (owner_id = (select auth.uid()) and split_part(audio_path, '/', 1) = (select auth.uid())::text);
create policy "Users delete their own tracks" on public.musify_tracks for delete to authenticated using (owner_id = (select auth.uid()));
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('musify-audio', 'musify-audio', true, 31457280, array['audio/mpeg','audio/mp4','audio/x-m4a','audio/aac','audio/wav','audio/x-wav','audio/flac','audio/ogg']);
create policy "Musify audio is public" on storage.objects for select to anon, authenticated using (bucket_id = 'musify-audio');
create policy "Users upload their own Musify audio" on storage.objects for insert to authenticated with check (bucket_id = 'musify-audio' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Users delete their own Musify audio" on storage.objects for delete to authenticated using (bucket_id = 'musify-audio' and (storage.foldername(name))[1] = (select auth.uid())::text);
