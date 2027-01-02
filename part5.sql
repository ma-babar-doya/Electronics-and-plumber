drop function if exists public_technicians();
create function public_technicians() returns table(name text,phone text,skill text,area text,photo text)
language sql security definer set search_path=public as
$$ select t.name,t.phone,t.skill,t.area,p.photo from technicians t left join profiles p on p.user_id=t.user_id where t.approved $$;
