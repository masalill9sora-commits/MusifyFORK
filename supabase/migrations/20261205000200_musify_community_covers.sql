alter table public.musify_tracks add column cover_path text check (cover_path is null or (char_length(cover_path) <= 240 and split_part(cover_path, '/', 1) = owner_id::text));
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('musify-covers', 'musify-covers', true, 5242880, array['image/jpeg','image/png','image/webp']);
create policy "Musify covers are public" on storage.objects for select to anon, authenticated using (bucket_id = 'musify-covers');
create policy "Users upload their own Musify covers" on storage.objects for insert to authenticated with check (bucket_id = 'musify-covers' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "Users delete their own Musify covers" on storage.objects for delete to authenticated using (bucket_id = 'musify-covers' and (storage.foldername(name))[1] = (select auth.uid())::text);
