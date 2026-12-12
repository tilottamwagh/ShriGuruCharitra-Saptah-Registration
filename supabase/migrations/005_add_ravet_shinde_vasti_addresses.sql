-- Adds Ravet and Shinde Vasti as address options. Run after 004_add_more_addresses.sql.
alter table public.datta_jayanti_registrations
  drop constraint if exists datta_jayanti_registrations_address_check;

alter table public.datta_jayanti_registrations
  add constraint datta_jayanti_registrations_address_check
  check (address in ('आकुर्डी','बिजलीनगर','वाल्हेकर वाडी','चिंचवड','Pradhikaran','Pimpri','Wakad','Moshi','Kivle','Ravet','Shinde Vasti','इतर'));
