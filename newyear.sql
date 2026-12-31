-- New Year 2027: member-only shared wall. Run once after schema.sql.
begin;
create table public.pathatlas_wishes (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  nickname text not null check (char_length(btrim(nickname)) between 1 and 32),
  body text not null check (char_length(btrim(body)) between 1 and 500),
  created_at timestamptz not null default now()
);
alter table public.pathatlas_wishes enable row level security;
revoke all on public.pathatlas_wishes from anon, authenticated;
grant select, delete on public.pathatlas_wishes to authenticated;
grant insert(nickname, body) on public.pathatlas_wishes to authenticated;
create policy wishes_read on public.pathatlas_wishes for select to authenticated using (public.pathatlas_role() is not null);
create policy wishes_create on public.pathatlas_wishes for insert to authenticated with check (author_id=auth.uid() and public.pathatlas_role() is not null);
create policy wishes_delete on public.pathatlas_wishes for delete to authenticated using (public.pathatlas_role() is not null and (author_id=auth.uid() or public.pathatlas_role()='owner'));
commit;
