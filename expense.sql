create table expenses(
 id bigint generated always as identity primary key,
 title text not null check(length(title) between 1 and 200),
 amount numeric not null check(amount>0),
 spent_on date not null default current_date);
alter table expenses enable row level security;
create policy admin_all on expenses for all using(is_admin()) with check(is_admin());
