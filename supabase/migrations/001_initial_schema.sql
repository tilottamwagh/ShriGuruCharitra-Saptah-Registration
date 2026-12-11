-- Review and run in Supabase SQL Editor. Creates new objects only.
create extension if not exists pgcrypto;
create table if not exists public.datta_jayanti_registrations(
 id uuid primary key default gen_random_uuid(),
 registration_number text not null unique,
 full_name text not null check(char_length(trim(full_name)) between 2 and 120),
 mobile_number text not null check(mobile_number ~ '^[6-9][0-9]{9}$'),
 gender text not null check(gender in ('महिला','पुरुष')),
 address text not null check(address in ('बिजलीनगर','वाल्हेकर वाडी','चिंचवड','इतर')),
 custom_address text,
 parayan_batch text not null check(parayan_batch in ('पहाटे ५:००','सकाळी ८:००','NA')),
 prahar_slot text not null,
 status text not null default 'confirmed' check(status in ('confirmed','cancelled')),
 created_at timestamptz not null default now(),updated_at timestamptz not null default now(),cancelled_at timestamptz,
 constraint custom_address_required check(address<>'इतर' or (custom_address is not null and char_length(trim(custom_address))>=2)),
 constraint valid_slot check(prahar_slot='NA' or prahar_slot in ('08-09','09-10','10-11','11-12','12-13','13-14','14-15','15-16','16-17','17-18','18-19','19-20'))
);
create index if not exists idx_datta_slot_status on public.datta_jayanti_registrations(gender,prahar_slot,status);
create index if not exists idx_datta_created on public.datta_jayanti_registrations(created_at desc);
create table if not exists public.prahar_slot_capacity(
 gender text not null check(gender in ('महिला','पुरुष')),
 slot_key text not null check(slot_key in ('08-09','09-10','10-11','11-12','12-13','13-14','14-15','15-16','16-17','17-18','18-19','19-20')),
 capacity integer not null default 14 check(capacity>0),primary key(gender,slot_key)
);
insert into public.prahar_slot_capacity(gender,slot_key,capacity)
select g.gender,s.slot_key,14 from (values('महिला'),('पुरुष')) g(gender)
cross join (values('08-09'),('09-10'),('10-11'),('11-12'),('12-13'),('13-14'),('14-15'),('15-16'),('16-17'),('17-18'),('18-19'),('19-20')) s(slot_key)
on conflict(gender,slot_key) do nothing;
alter table public.datta_jayanti_registrations enable row level security;
alter table public.prahar_slot_capacity enable row level security;
revoke all on public.datta_jayanti_registrations from anon,authenticated;
revoke all on public.prahar_slot_capacity from anon,authenticated;

create or replace function public.get_prahar_availability(p_gender text)
returns table(slot_key text,confirmed_count bigint,capacity integer)
language plpgsql security definer set search_path=public as $$
begin
 if p_gender not in ('महिला','पुरुष') then raise exception 'Invalid gender'; end if;
 return query select c.slot_key,count(r.id) filter(where r.status='confirmed'),c.capacity
 from public.prahar_slot_capacity c left join public.datta_jayanti_registrations r
 on r.gender=c.gender and r.prahar_slot=c.slot_key
 where c.gender=p_gender group by c.slot_key,c.capacity order by c.slot_key;
end;$$;

create or replace function public.submit_saptah_registration(
 p_full_name text,p_mobile_number text,p_gender text,p_address text,p_custom_address text,p_parayan_batch text,p_prahar_slot text
) returns jsonb language plpgsql security definer set search_path=public as $$
declare v_capacity integer;v_count bigint;v_number text;v_id uuid;
begin
 if p_gender not in ('महिला','पुरुष') then return jsonb_build_object('success',false,'code','INVALID_GENDER','message','विभाग चुकीचा आहे.'); end if;
 if p_prahar_slot<>'NA' then
  if p_prahar_slot not in ('08-09','09-10','10-11','11-12','12-13','13-14','14-15','15-16','16-17','17-18','18-19','19-20') then return jsonb_build_object('success',false,'code','INVALID_SLOT','message','प्रहर बॅच चुकीची आहे.'); end if;
  select capacity into v_capacity from public.prahar_slot_capacity where gender=p_gender and slot_key=p_prahar_slot for update;
  if v_capacity is null then return jsonb_build_object('success',false,'code','INVALID_SLOT','message','प्रहर बॅच उपलब्ध नाही.'); end if;
  select count(*) into v_count from public.datta_jayanti_registrations where gender=p_gender and prahar_slot=p_prahar_slot and status='confirmed';
  if v_count>=v_capacity then return jsonb_build_object('success',false,'code','SLOT_FULL','message','हा प्रहर बॅच पूर्ण झाला आहे. कृपया दुसरी वेळ निवडा.'); end if;
 end if;
 v_number:='SGS-'||to_char(now() at time zone 'Asia/Kolkata','YYYYMMDD')||'-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,8));
 insert into public.datta_jayanti_registrations(registration_number,full_name,mobile_number,gender,address,custom_address,parayan_batch,prahar_slot)
 values(v_number,trim(p_full_name),trim(p_mobile_number),p_gender,p_address,nullif(trim(coalesce(p_custom_address,'')),''),p_parayan_batch,p_prahar_slot)
 returning id into v_id;
 return jsonb_build_object('success',true,'id',v_id,'registration_number',v_number);
end;$$;

create or replace function public.cancel_saptah_registration(p_registration_id uuid)
returns jsonb language plpgsql security definer set search_path=public as $$
declare v_id uuid;
begin
 update public.datta_jayanti_registrations set status='cancelled',cancelled_at=now(),updated_at=now()
 where id=p_registration_id and status='confirmed' returning id into v_id;
 if v_id is null then return jsonb_build_object('success',false,'message','नोंदणी सापडली नाही किंवा आधीच रद्द झाली आहे.'); end if;
 return jsonb_build_object('success',true,'id',v_id);
end;$$;
revoke all on function public.get_prahar_availability(text) from public,anon,authenticated;
revoke all on function public.submit_saptah_registration(text,text,text,text,text,text,text) from public,anon,authenticated;
revoke all on function public.cancel_saptah_registration(uuid) from public,anon,authenticated;
grant execute on function public.get_prahar_availability(text) to service_role;
grant execute on function public.submit_saptah_registration(text,text,text,text,text,text,text) to service_role;
grant execute on function public.cancel_saptah_registration(uuid) to service_role;
