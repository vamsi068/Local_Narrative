-- =============================================================================
-- QUICK NON-DESTRUCTIVE UPDATE: SWITCH TO REAL LOCAL NARRATIVE CAFÉ PHOTOS
-- =============================================================================
-- Run this in Supabase SQL Editor if you ALREADY ran local_narrative_schema.sql
-- and want to update image paths without resetting your reservations/reviews.
-- =============================================================================

begin;

-- About Page (Hero Night Exterior + Inset Night Courtyard + Visit Us Courtyard)
update public.page_sections
set
  hero_image_url = 'assets/images/cafe_exterior_night.jpg',
  secondary_image_url = 'assets/images/courtyard_night.jpg',
  extra_data = jsonb_set(
    extra_data,
    '{visit_card_image_url}',
    '"assets/images/courtyard_night.jpg"'::jsonb
  ),
  updated_at = now()
where page_slug = 'about';

-- About Philosophy 3-Photo Strip
update public.about_philosophy_items
set image_url = 'assets/images/courtyard_night.jpg'
where step_number = '01';

update public.about_philosophy_items
set image_url = 'assets/images/courtyard_daylight.jpg'
where step_number = '03';

-- Home Page
update public.page_sections
set hero_image_url = 'assets/images/courtyard_daylight.jpg', updated_at = now()
where page_slug = 'home';

-- Menu Page
update public.page_sections
set hero_image_url = 'assets/images/courtyard_night.jpg', updated_at = now()
where page_slug = 'menu';

-- Gallery Page & Cards
update public.page_sections
set hero_image_url = 'assets/images/courtyard_night.jpg', updated_at = now()
where page_slug = 'gallery';

update public.gallery_items
set image_url = 'assets/images/courtyard_night.jpg'
where title = 'The Green Courtyard';

update public.gallery_items
set image_url = 'assets/images/courtyard_daylight.jpg'
where title = 'Indoor Seating';

update public.gallery_items
set image_url = 'assets/images/cafe_exterior_night.jpg'
where title = 'Visit Us At Night';

-- Offers Page
update public.page_sections
set hero_image_url = 'assets/images/courtyard_night.jpg', updated_at = now()
where page_slug = 'offers';

-- Reviews Page & Visit Thumbnails
update public.page_sections
set
  hero_image_url = 'assets/images/cafe_exterior_night.jpg',
  extra_data = jsonb_set(
    extra_data,
    '{banner_image_url}',
    '"assets/images/courtyard_night.jpg"'::jsonb
  ),
  updated_at = now()
where page_slug = 'reviews';

update public.reviews
set photo_url = 'assets/images/courtyard_night.jpg'
where guest_name = 'Priya Sharma';

update public.reviews
set photo_url = 'assets/images/courtyard_daylight.jpg'
where guest_name = 'Mohammed Faizan';

update public.reviews
set photo_url = 'assets/images/cafe_exterior_night.jpg'
where guest_name in ('Dr. Ananya Rao', 'Vikram Mehta');

-- Contact Page
update public.page_sections
set
  hero_image_url = 'assets/images/courtyard_night.jpg',
  secondary_image_url = 'assets/images/courtyard_daylight.jpg',
  updated_at = now()
where page_slug = 'contact';

-- Book a Table Page
update public.page_sections
set hero_image_url = 'assets/images/courtyard_daylight.jpg', updated_at = now()
where page_slug = 'book_table';

-- Menu Items (Butter Croissant, Peri Peri Fries, Chocolate Brownie)
update public.menu_items
set image_url = 'assets/images/butter_croissant.jpg'
where name = 'Butter Croissant';

update public.menu_items
set image_url = 'assets/images/peri_peri_fries.jpg'
where name = 'Peri Peri Fries';

update public.menu_items
set image_url = 'assets/images/chocolate_brownie.jpg'
where name = 'Chocolate Brownie';

-- Offers matching Peri Peri Fries
update public.offers
set image_url = 'assets/images/peri_peri_fries.jpg'
where title = 'Evening Happy Hours';

-- Menu Items (Signature Cold Brew, Café Latte, Cappuccino, Cold Coffee Frappe)
update public.menu_items
set image_url = 'assets/images/signature_cold_brew.jpg'
where name = 'Signature Cold Brew';

update public.menu_items
set image_url = 'assets/images/cafe_latte.jpg'
where name = 'Café Latte';

update public.menu_items
set image_url = 'assets/images/cappuccino.jpg'
where name = 'Cappuccino';

update public.menu_items
set image_url = 'assets/images/cold_coffee_frappe.jpg'
where name = 'Cold Coffee Frappe';

-- Matching Latte & Cold Brew accents across Home, Menu, Reviews, Book a Table, About & Gallery
update public.page_sections
set secondary_image_url = 'assets/images/cafe_latte.jpg', updated_at = now()
where page_slug in ('home', 'menu', 'reviews', 'book_table');

update public.about_philosophy_items
set image_url = 'assets/images/cafe_latte.jpg'
where step_number = '02';

update public.gallery_items
set image_url = 'assets/images/signature_cold_brew.jpg'
where title = 'Signature Cold Brew';

update public.reviews
set photo_url = 'assets/images/cafe_latte.jpg'
where guest_name = 'Arjun R.';

-- Menu Coffee + Croissant Combo Banner & Offers Duo
update public.page_sections
set
  extra_data = jsonb_set(
    extra_data,
    '{combo_image_url}',
    '"assets/images/butter_croissant.jpg"'::jsonb
  ),
  updated_at = now()
where page_slug = 'menu';

update public.menu_items
set image_url = 'assets/images/butter_croissant.jpg'
where name = 'Coffee & Croissant Duo';

update public.offers
set image_url = 'assets/images/butter_croissant.jpg'
where title = 'Coffee & Croissant Duo';

commit;
