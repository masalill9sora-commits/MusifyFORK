revoke all privileges on table public.musify_tracks from public, anon, authenticated;
grant select on table public.musify_tracks to anon, authenticated;
grant insert, delete on table public.musify_tracks to authenticated;
