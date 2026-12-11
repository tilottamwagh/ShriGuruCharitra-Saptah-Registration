-- Adds independent capacity for each Kendra. Run after 001_initial_schema.sql.
alter table public.datta_jayanti_registrations
  add column if not exists tenant text not null default 'bijalinagar'
  check (tenant in ('akurdi','bijalinagar','ravet'));

alter table public.prahar_slot_capacity
  add column if not exists tenant text not null default 'bijalinagar'
  check (tenant in ('akurdi','bijalinagar','ravet'));

alter table public.prahar_slot_capacity drop constraint if exists prahar_slot_capacity_pkey;
alter table public.prahar_slot_capacity add primary key (tenant, gender, slot_key);

insert into public.prahar_slot_capacity(tenant,gender,slot_key,capacity)
select t.tenant,g.gender,s.slot_key,14
from (values ('akurdi'),('bijalinagar'),('ravet')) t(tenant)
cross join (values ('महिला'),('पुरुष')) g(gender)
cross join (values ('08-09'),('09-10'),('10-11'),('11-12'),('12-13'),('13-14'),('14-15'),('15-16'),('16-17'),('17-18'),('18-19'),('19-20')) s(slot_key)
on conflict (tenant,gender,slot_key) do nothing;

create index if not exists idx_datta_tenant_slot_status
on public.datta_jayanti_registrations(tenant,gender,prahar_slot,status);

create or replace function public.get_prahar_availability(p_tenant text,p_gender text)
returns table(slot_key text,confirmed_count bigint,capacity integer)
language plpgsql security definer set search_path=public as $$
begin
 if p_tenant not in ('akurdi','bijalinagar','ravet') or p_gender not in ('महिला','पुरुष') then raise exception 'Invalid tenant or gender'; end if;
 return query select c.slot_key,count(r.id) filter(where r.status='confirmed'),c.capacity
 from public.prahar_slot_capacity c left join public.datta_jayanti_registrations r
 on r.tenant=c.tenant and r.gender=c.gender and r.prahar_slot=c.slot_key
 where c.tenant=p_tenant and c.gender=p_gender group by c.slot_key,c.capacity order by c.slot_key;
end;$$;

create or replace function public.submit_saptah_registration(
 p_tenant text,p_full_name text,p_mobile_number text,p_gender text,p_address text,p_custom_address text,p_parayan_batch text,p_prahar_slot text
) returns jsonb language plpgsql security definer set search_path=public as $$
declare v_capacity integer;v_count bigint;v_number text;v_id uuid;
begin
 if p_tenant not in ('akurdi','bijalinagar','ravet') then return jsonb_build_object('success',false,'code','INVALID_TENANT','message','केंद्र चुकीचे आहे.'); end if;
 if p_gender not in ('महिला','पुरुष') then return jsonb_build_object('success',false,'code','INVALID_GENDER','message','विभाग चुकीचा आहे.'); end if;
 if p_prahar_slot<>'NA' then
  select capacity into v_capacity from public.prahar_slot_capacity where tenant=p_tenant and gender=p_gender and slot_key=p_prahar_slot for update;
  if v_capacity is null then return jsonb_build_object('success',false,'code','INVALID_SLOT','message','प्रहर बॅच उपलब्ध नाही.'); end if;
  select count(*) into v_count from public.datta_jayanti_registrations where tenant=p_tenant and gender=p_gender and prahar_slot=p_prahar_slot and status='confirmed';
  if v_count>=v_capacity then return jsonb_build_object('success',false,'code','SLOT_FULL','message','या केंद्रातील हा प्रहर बॅच पूर्ण झाला आहे. कृपया दुसरी वेळ निवडा.'); end if;
 end if;
 v_number:='SGS-'||to_char(now() at time zone 'Asia/Kolkata','YYYYMMDD')||'-'||upper(substr(replace(gen_random_uuid()::text,'-',''),1,8));
 insert into public.datta_jayanti_registrations(registration_number,tenant,full_name,mobile_number,gender,address,custom_address,parayan_batch,prahar_slot)
 values(v_number,p_tenant,trim(p_full_name),trim(p_mobile_number),p_gender,p_address,nullif(trim(coalesce(p_custom_address,'')),''),p_parayan_batch,p_prahar_slot) returning id into v_id;
 return jsonb_build_object('success',true,'id',v_id,'registration_number',v_number);
end;$$;

revoke all on function public.get_prahar_availability(text,text) from public,anon,authenticated;
revoke all on function public.submit_saptah_registration(text,text,text,text,text,text,text,text) from public,anon,authenticated;
grant execute on function public.get_prahar_availability(text,text) to service_role;
grant execute on function public.submit_saptah_registration(text,text,text,text,text,text,text,text) to service_role;
