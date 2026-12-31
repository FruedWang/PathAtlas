begin;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values ('pathatlas-memories','pathatlas-memories',false,4194304,array['image/jpeg']);
create table public.pathatlas_memories (
 id uuid primary key,
 object_path text not null unique check (object_path=id::text||'.jpg'),
 album text not null check(album in ('campus','hometown','travel','friends','daily','other')),
 taken_on date,
 created_at timestamptz not null default now()
);
alter table public.pathatlas_memories enable row level security;
revoke all on public.pathatlas_memories from anon,authenticated;
grant select,delete on public.pathatlas_memories to authenticated;
grant insert(id,object_path,album,taken_on) on public.pathatlas_memories to authenticated;
create policy memories_read on public.pathatlas_memories for select to authenticated using(public.pathatlas_role() in ('owner','friend'));
create policy memories_create on public.pathatlas_memories for insert to authenticated with check(public.pathatlas_role()='owner');
create policy memories_delete on public.pathatlas_memories for delete to authenticated using(public.pathatlas_role()='owner');
create policy memories_storage_read on storage.objects for select to authenticated using(bucket_id='pathatlas-memories' and public.pathatlas_role() in ('owner','friend'));
create policy memories_storage_create on storage.objects for insert to authenticated with check(bucket_id='pathatlas-memories' and public.pathatlas_role()='owner' and name ~ '^[0-9a-f-]{36}\.jpg$');
create policy memories_storage_delete on storage.objects for delete to authenticated using(bucket_id='pathatlas-memories' and public.pathatlas_role()='owner');
commit;

-- 2027 shared gallery upgrade. Existing installations: run only the following transaction.
begin;
-- Existing photos remain; new uploads track their author.
alter table public.pathatlas_memories add column if not exists uploader_id uuid;
alter table public.pathatlas_memories alter column uploader_id set default auth.uid();
alter policy memories_create on public.pathatlas_memories with check (public.pathatlas_role() in ('owner','friend') and uploader_id=auth.uid() and exists (select 1 from storage.objects o where o.bucket_id='pathatlas-memories' and o.name=object_path and o.owner_id=auth.uid()::text));
alter policy memories_delete on public.pathatlas_memories using (public.pathatlas_role()='owner' or (public.pathatlas_role()='friend' and uploader_id=auth.uid()));
alter policy memories_storage_create on storage.objects with check (bucket_id='pathatlas-memories' and public.pathatlas_role() in ('owner','friend') and name ~ '^[0-9a-f-]{36}[.]jpg$' and owner_id=auth.uid()::text);
alter policy memories_storage_delete on storage.objects using (bucket_id='pathatlas-memories' and (public.pathatlas_role()='owner' or (public.pathatlas_role()='friend' and owner_id=auth.uid()::text)));
commit;
