-- =============================================================================
-- UPDATE PHONE NUMBER, ADDRESS & GOOGLE MAPS LINK ACROSS THE ENTIRE WEBSITE
-- =============================================================================
-- Run this in Supabase SQL Editor to update site_settings & form placeholders
-- immediately without resetting any tables.
-- =============================================================================

begin;

update public.site_settings
set
  phone_primary = '+91 91213 11663',
  phone_secondary = '',
  address_title = 'Local Narrative Café',
  address_line = 'RR Gardens, Plot No. 69, High School Rd, opp. Lahari Hospital, Patamata, Guru Nanak Colony, Vijayawada, Andhra Pradesh 520007',
  short_address = 'RR Gardens, Plot No. 69, High School Rd, opp. Lahari Hospital, Patamata, Guru Nanak Colony, Vijayawada, Andhra Pradesh 520007',
  maps_url = 'https://maps.app.goo.gl/EV9fvNPVBM8dbgW8A',
  google_review_url = 'https://maps.app.goo.gl/EV9fvNPVBM8dbgW8A',
  map_landmark_primary = 'High School Rd',
  map_landmark_secondary = 'Opp. Lahari Hospital',
  updated_at = now()
where slug = 'default';

update public.page_sections
set
  extra_data = jsonb_set(
    extra_data,
    '{phone_placeholder}',
    '"+91 91213 11663"'::jsonb
  ),
  updated_at = now()
where page_slug in ('contact', 'book_table');

commit;
