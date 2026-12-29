create table technicians(
 user_id uuid primary key default auth.uid() references auth.users on delete cascade,
 name text not null check(length(name) between 2 and 80),
 phone text not null check(phone ~ '^01[0-9]{9}$'),
 skill text not null, area text not null,
 approved boolean not null default false,
 created_at timestamptz not null default now());
alter table technicians enable row level security;
create policy tech_insert on technicians for insert with check(user_id=auth.uid() and not approved);
create policy tech_select on technicians for select using(user_id=auth.uid() or is_admin());
create policy tech_admin on technicians for update using(is_admin()) with check(is_admin());
alter table bookings add column technician_id uuid references technicians(user_id) on delete set null;
create policy tech_jobs on bookings for select using(technician_id=auth.uid() and exists(select 1 from technicians t where t.user_id=auth.uid() and t.approved));
create function tech_status(p_id bigint,p_status text) returns boolean language plpgsql security definer set search_path=public as $$
begin
 update bookings set status=p_status where id=p_id and technician_id=auth.uid()
  and exists(select 1 from technicians t where t.user_id=auth.uid() and t.approved)
  and ((status='Technician Assigned' and p_status='In Progress') or (status='In Progress' and p_status='Completed'));
 return found;
end $$;
