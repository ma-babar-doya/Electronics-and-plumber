create table profiles(
 user_id uuid primary key default auth.uid() references auth.users on delete cascade,
 name text check(length(name)<=80), phone text check(length(phone)<=15), address text check(length(address)<=300),
 photo text check(length(photo)<=200000));
alter table profiles enable row level security;
create policy own_all on profiles for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy admin_read on profiles for select using(is_admin());
create function update_my_tech(p_name text,p_phone text,p_skill text,p_area text) returns void language sql security definer set search_path=public as
$$ update technicians set name=p_name,phone=p_phone,skill=p_skill,area=p_area where user_id=auth.uid() $$;
