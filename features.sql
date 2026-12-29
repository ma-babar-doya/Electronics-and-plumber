create table reviews(id bigint generated always as identity primary key,
 name text not null check(length(name) between 2 and 60), rating int not null check(rating between 1 and 5),
 comment text not null check(length(comment) between 3 and 500), approved boolean not null default false,
 created_at timestamptz not null default now());
alter table reviews enable row level security;
create policy r_read on reviews for select using(approved or is_admin());
create policy r_add on reviews for insert with check(not approved);
create policy r_upd on reviews for update using(is_admin()) with check(is_admin());
create policy r_del on reviews for delete using(is_admin());
create table gallery(id bigint generated always as identity primary key, title text not null, url text not null, created_at timestamptz not null default now());
alter table gallery enable row level security;
create policy g_read on gallery for select using(true);
create policy g_admin on gallery for all using(is_admin()) with check(is_admin());
insert into storage.buckets(id,name,public) values('gallery','gallery',true) on conflict do nothing;
create policy g_upload on storage.objects for insert with check(bucket_id='gallery' and is_admin());
create function public_technicians() returns table(name text,skill text,area text) language sql security definer set search_path=public as
$$ select name,skill,area from technicians where approved $$;
