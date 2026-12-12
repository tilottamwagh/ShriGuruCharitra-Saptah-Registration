-- Translate the additional address labels to Marathi.
alter table public.datta_jayanti_registrations drop constraint if exists datta_jayanti_registrations_address_check;
alter table public.datta_jayanti_registrations add constraint datta_jayanti_registrations_address_check check (
  address in ('आकुर्डी','बिजलीनगर','वाल्हेकर वाडी','चिंचवड','निगडी प्राधिकरण','पिंपरी','वाकड','मोशी','किवळे','रावेत','शिंदे वस्ती','इतर')
);
