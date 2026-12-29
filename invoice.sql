create table invoices(
 id bigint generated always as identity primary key,
 code text unique not null default 'INV-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,8)),
 kind text not null check(kind in('কোটেশন','ইনভয়েস')),
 name text not null, phone text not null check(phone ~ '^01[0-9]{9}$'), booking_code text,
 items jsonb not null,
 discount numeric not null default 0 check(discount>=0),
 paid numeric not null default 0 check(paid>=0),
 created_at timestamptz not null default now());
alter table invoices enable row level security;
create policy admin_all on invoices for all using(is_admin()) with check(is_admin());
create function get_invoice(p_code text,p_phone text) returns setof invoices
language sql security definer set search_path=public as
$$ select * from invoices where code=upper(trim(p_code)) and phone=trim(p_phone) $$;
