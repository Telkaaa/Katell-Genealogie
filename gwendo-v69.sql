begin;
create table public.gwendo_portal_v69 (
 owner_id uuid not null references auth.users(id) on delete cascade,
 viewer_id uuid primary key references auth.users(id) on delete cascade,
 active boolean not null default false,
 payload jsonb not null,
 updated_at timestamptz not null default now(),
 check (owner_id <> viewer_id)
);
alter table public.gwendo_portal_v69 enable row level security;
revoke all on public.gwendo_portal_v69 from anon, authenticated;
grant select,insert,update,delete on public.gwendo_portal_v69 to authenticated;
create policy gwendo_admin on public.gwendo_portal_v69 for all to authenticated
using (auth.uid() = owner_id and auth.uid() = '2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid)
with check (auth.uid() = owner_id and auth.uid() = '2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid);
create policy gwendo_viewer on public.gwendo_portal_v69 for select to authenticated
using (active and auth.uid() = viewer_id);


create table public.gwendo_collective_v69(owner_id uuid primary key references auth.users(id) on delete cascade,payload jsonb not null,updated_at timestamptz not null default now());
alter table public.gwendo_collective_v69 enable row level security;
revoke all on public.gwendo_collective_v69 from public,anon,authenticated;
grant select,insert,update,delete on public.gwendo_collective_v69 to authenticated;
create policy gwendo_collective_admin on public.gwendo_collective_v69 for all to authenticated using (auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid and owner_id=auth.uid()) with check (auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid and owner_id=auth.uid());
create policy gwendo_collective_viewer on public.gwendo_collective_v69 for select to authenticated using (owner_id='2988aea9-59c3-4960-af9a-faccf7426e5e' and exists(select 1 from public.gwendo_portal_v69 p where p.viewer_id=auth.uid() and p.owner_id='2988aea9-59c3-4960-af9a-faccf7426e5e' and p.active));
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('katell-gwendo-sync','katell-gwendo-sync',false,52428800,array['application/json']);
create policy gwendo_sync_admin on storage.objects for all to authenticated using (bucket_id='katell-gwendo-sync' and auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid and (storage.foldername(name))[1]=auth.uid()::text) with check (bucket_id='katell-gwendo-sync' and auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid and (storage.foldername(name))[1]=auth.uid()::text);
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('katell-gwendo-visuels','katell-gwendo-visuels',false,10485760,array['image/jpeg','image/png','image/webp','application/pdf']);
create policy gwendo_visuels_admin on storage.objects for all to authenticated using (bucket_id='katell-gwendo-visuels' and auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid and (storage.foldername(name))[1]=auth.uid()::text) with check (bucket_id='katell-gwendo-visuels' and auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid and (storage.foldername(name))[1]=auth.uid()::text);
create table public.kg_gwendo_messages_v69(id uuid primary key default gen_random_uuid(),viewer_id uuid not null default auth.uid() references auth.users(id) on delete cascade,espace text not null check(espace='gwendo'),nom text not null, categorie text not null, sujet text not null, corps text not null, reponse text not null default '', statut text not null default 'non_lu',created_at timestamptz not null default now());
alter table public.kg_gwendo_messages_v69 enable row level security;
revoke all on public.kg_gwendo_messages_v69 from public,anon,authenticated;
grant select,delete on public.kg_gwendo_messages_v69 to authenticated;
grant insert(espace,nom,categorie,sujet,corps),update(reponse,statut) on public.kg_gwendo_messages_v69 to authenticated;
create policy admin_all on public.kg_gwendo_messages_v69 for all to authenticated using (auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid) with check (auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid);
create policy viewer_read on public.kg_gwendo_messages_v69 for select to authenticated using (viewer_id=auth.uid() and exists(select 1 from public.gwendo_portal_v69 p where p.viewer_id=auth.uid() and p.owner_id='2988aea9-59c3-4960-af9a-faccf7426e5e' and p.active));
create policy viewer_insert on public.kg_gwendo_messages_v69 for insert to authenticated with check (viewer_id=auth.uid() and exists(select 1 from public.gwendo_portal_v69 p where p.viewer_id=auth.uid() and p.owner_id='2988aea9-59c3-4960-af9a-faccf7426e5e' and p.active) and statut='non_lu' and reponse='');
create table public.kg_gwendo_photos_v69(id uuid primary key default gen_random_uuid(),viewer_id uuid not null default auth.uid() references auth.users(id) on delete cascade,espace text not null check(espace='gwendo'),ancestor text not null, photo_date text, lieu text, description text, src text not null check(length(src)<=450000), statut text not null default 'attente',created_at timestamptz not null default now());
alter table public.kg_gwendo_photos_v69 enable row level security;
revoke all on public.kg_gwendo_photos_v69 from public,anon,authenticated;
grant select,delete on public.kg_gwendo_photos_v69 to authenticated;
grant insert(espace,ancestor,photo_date,lieu,description,src),update(statut) on public.kg_gwendo_photos_v69 to authenticated;
create policy admin_all on public.kg_gwendo_photos_v69 for all to authenticated using (auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid) with check (auth.uid()='2988aea9-59c3-4960-af9a-faccf7426e5e'::uuid);
create policy viewer_read on public.kg_gwendo_photos_v69 for select to authenticated using (viewer_id=auth.uid() and exists(select 1 from public.gwendo_portal_v69 p where p.viewer_id=auth.uid() and p.owner_id='2988aea9-59c3-4960-af9a-faccf7426e5e' and p.active));
create policy viewer_insert on public.kg_gwendo_photos_v69 for insert to authenticated with check (viewer_id=auth.uid() and exists(select 1 from public.gwendo_portal_v69 p where p.viewer_id=auth.uid() and p.owner_id='2988aea9-59c3-4960-af9a-faccf7426e5e' and p.active) and statut='attente');
commit;
