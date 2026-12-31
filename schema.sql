-- PathAtlas v2. Run once in a new Supabase project, with email confirmation enabled.
begin;
create table public.pathatlas_members (
  email text primary key check (email = lower(btrim(email)) and length(email) <= 254),
  role text not null check (role in ('owner','friend')),
  created_at timestamptz not null default now()
);
create unique index pathatlas_single_owner on public.pathatlas_members ((role)) where role='owner';
create table public.pathatlas_private (
  user_id uuid primary key references auth.users(id) on delete cascade,
  document jsonb not null default '{"entries":[],"profile":{},"favoriteIds":[]}'::jsonb check (jsonb_typeof(document)='object'),
  revision bigint not null default 0 check (revision >= 0)
);
create table public.pathatlas_shared (
  id text primary key,
  entry jsonb not null check (jsonb_typeof(entry)='object' and entry->>'id'=id and entry->>'type' in ('career','graduate','undergrad','industry')),
  revision bigint not null default 0 check (revision >= 0)
);
alter table public.pathatlas_members enable row level security;
alter table public.pathatlas_private enable row level security;
alter table public.pathatlas_shared enable row level security;
revoke all on public.pathatlas_members,public.pathatlas_private,public.pathatlas_shared from anon,authenticated;
grant select,insert,delete on public.pathatlas_members to authenticated;
grant select,insert,update on public.pathatlas_private to authenticated;
grant select,insert,update,delete on public.pathatlas_shared to authenticated;
-- Role is derived from the verified Auth user and explicit owner-managed allowlist, never from user-editable metadata.
create function public.pathatlas_role() returns text language sql stable security definer set search_path = '' as $$
 select m.role from public.pathatlas_members m join auth.users u on lower(u.email)=m.email
 where u.id=auth.uid() and u.email_confirmed_at is not null limit 1;
$$;
revoke all on function public.pathatlas_role() from public,anon;
grant execute on function public.pathatlas_role() to authenticated;
create policy members_owner_read on public.pathatlas_members for select to authenticated using (public.pathatlas_role()='owner');
create policy members_owner_invite on public.pathatlas_members for insert to authenticated with check (public.pathatlas_role()='owner' and role='friend');
create policy members_owner_revoke on public.pathatlas_members for delete to authenticated using (public.pathatlas_role()='owner' and role='friend');
create policy private_read on public.pathatlas_private for select to authenticated using (user_id=auth.uid() and public.pathatlas_role() is not null);
create policy private_insert on public.pathatlas_private for insert to authenticated with check (user_id=auth.uid() and public.pathatlas_role() is not null and revision=0);
create policy private_update on public.pathatlas_private for update to authenticated using (user_id=auth.uid() and public.pathatlas_role() is not null) with check (user_id=auth.uid() and public.pathatlas_role() is not null);
create policy shared_read on public.pathatlas_shared for select to authenticated using (public.pathatlas_role() is not null);
create policy shared_insert on public.pathatlas_shared for insert to authenticated with check (public.pathatlas_role()='owner' and revision=0);
create policy shared_update on public.pathatlas_shared for update to authenticated using (public.pathatlas_role()='owner') with check (public.pathatlas_role()='owner');
create policy shared_delete on public.pathatlas_shared for delete to authenticated using (public.pathatlas_role()='owner');
commit;
-- After you register and verify YOUR email in Supabase Auth, run the following separately.
-- Replace the placeholder with your actual verified login email; do not commit it to GitHub.
-- insert into public.pathatlas_members(email, role) values (lower('YOUR_EMAIL_HERE'), 'owner');
