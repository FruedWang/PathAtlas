-- Owner-only workspace. No personal data belongs in this migration.
begin;
create table if not exists public.pathatlas_owner_workspace (
 id integer primary key check(id=1),
 document jsonb not null default '{"profile":{},"projects":[],"tasks":[]}'::jsonb check(jsonb_typeof(document)='object'),
 revision bigint not null default 0 check(revision>=0)
);
alter table public.pathatlas_owner_workspace enable row level security;
revoke all on public.pathatlas_owner_workspace from anon,authenticated;
grant select,update on public.pathatlas_owner_workspace to authenticated;
create policy owner_workspace_read on public.pathatlas_owner_workspace for select to authenticated using(public.pathatlas_role()='owner');
create policy owner_workspace_write on public.pathatlas_owner_workspace for update to authenticated using(public.pathatlas_role()='owner') with check(public.pathatlas_role()='owner');
insert into public.pathatlas_owner_workspace(id) values(1) on conflict do nothing;
commit;
