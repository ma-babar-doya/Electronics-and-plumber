create table settings(id bigint generated always as identity primary key, key text not null unique, value text not null check(length(value)<=500));
alter table settings enable row level security;
create policy s_read on settings for select using(true);
create policy s_admin on settings for all using(is_admin()) with check(is_admin());
alter table complaints add constraint complaints_len check(length(name)<=80 and length(phone)<=15 and length(detail)<=1000 and length(coalesce(booking_code,''))<=20);
create policy public_add on complaints for insert with check(status='Open');
