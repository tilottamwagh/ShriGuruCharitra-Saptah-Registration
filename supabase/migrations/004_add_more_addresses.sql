-- Adds additional address options. Run after 003_add_akurdi_address.sql.
alter table public.datta_jayanti_registrations
  drop constraint if exists datta_jayanti_registrations_address_check;

alter table public.datta_jayanti_registrations
  add constraint datta_jayanti_registrations_address_check
  check (address in ('आकुर्डी','बिजलीनगर','वाल्हेकर वाडी','चिंचवड','Pradhikaran','Pimpri','Wakad','Moshi','Kivle','इतर'));
