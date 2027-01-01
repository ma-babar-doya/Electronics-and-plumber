alter table booking_admin add column if not exists visit_at timestamptz;
alter table booking_admin add column if not exists hours numeric not null default 2 check(hours>0 and hours<=24);
create or replace function check_conflict() returns trigger language plpgsql security definer set search_path=public as $$
declare bid bigint; t uuid; s timestamptz; h numeric; st text;
begin
 if tg_table_name='bookings' then bid:=new.id; else bid:=new.booking_id; end if;
 select b.technician_id,a.visit_at,a.hours,b.status into t,s,h,st from bookings b join booking_admin a on a.booking_id=b.id where b.id=bid;
 if t is null or s is null or st in('Completed','Cancelled') then return null; end if;
 perform pg_advisory_xact_lock(hashtext(t::text));
 if exists(select 1 from bookings b join booking_admin a on a.booking_id=b.id
  where b.id<>bid and b.technician_id=t and b.status not in('Completed','Cancelled') and a.visit_at is not null
  and a.visit_at < s + h*interval '1 hour' and s < a.visit_at + a.hours*interval '1 hour')
 then raise exception 'এই টেকনিশিয়ানের ওই সময়ে অন্য কাজ আছে'; end if;
 return null;
end $$;
drop trigger if exists conflict_b on bookings;
create trigger conflict_b after update of technician_id,status on bookings for each row execute function check_conflict();
drop trigger if exists conflict_a on booking_admin;
create trigger conflict_a after insert or update on booking_admin for each row execute function check_conflict();
