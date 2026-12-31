create table admins(user_id uuid primary key references auth.users on delete cascade);
alter table admins enable row level security;
create function is_admin() returns boolean language sql security definer set search_path=public as
$$ select exists(select 1 from admins where user_id=auth.uid()) $$;
create table bookings(
 id bigint generated always as identity primary key,
 code text unique not null default 'MBD-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,8)),
 user_id uuid references auth.users on delete set null default auth.uid(),
 name text not null check(length(name) between 2 and 80),
 phone text not null check(phone ~ '^01[0-9]{9}$'),
 service text not null check(length(service)<600),
 address text not null check(length(address)<300),
 problem text not null check(length(problem)<1000),
 preferred date,
 status text not null default 'Pending' check(status in('Pending','Confirmed','Technician Assigned','In Progress','Completed','Cancelled')),
 created_at timestamptz not null default now());
alter table bookings enable row level security;
create policy read_own on bookings for select using(user_id=auth.uid() or is_admin());
create policy admin_update on bookings for update using(is_admin()) with check(is_admin());
create function create_booking(p_name text,p_phone text,p_service text,p_address text,p_problem text,p_date date)
returns text language sql security definer set search_path=public as
$$ insert into bookings(name,phone,service,address,problem,preferred) values(p_name,p_phone,p_service,p_address,p_problem,p_date) returning code $$;
create function track_booking(p_code text,p_phone text) returns table(service text,status text,created_at timestamptz)
language sql security definer set search_path=public as
$$ select service,status,created_at from bookings where code=upper(trim(p_code)) and phone=trim(p_phone) $$;
