-- =============================================================================
-- LOCAL NARRATIVE CAFÉ — COMPLETE SUPABASE POSTGRESQL SCHEMA, RLS & SEED DATA
-- =============================================================================
-- Project URL : https://imgbfimjsjbyuayzomfh.supabase.co
-- Instructions: Open Supabase Dashboard -> SQL Editor -> New Query ->
--               Paste this entire file and click "Run".
--
-- Features:
--   * 100% database-driven content for all pages (Home, About, Menu, Gallery,
--     Offers & Events, Reviews, Contact, Book a Table) — zero hardcoded app data.
--   * Explicit Data API grants (anon & authenticated) + Row Level Security (RLS)
--     on every table in `public`.
--   * Interactive write tables for Table Reservations, Contact Messages,
--     Guest Reviews, Review Likes, Newsletter Subscriptions, and Cart Orders.
-- =============================================================================

begin;

-- -----------------------------------------------------------------------------
-- 1. CLEAN RESET (safe to re-run from scratch in SQL Editor)
-- -----------------------------------------------------------------------------
drop table if exists public.orders cascade;
drop table if exists public.newsletter_subscribers cascade;
drop table if exists public.contact_messages cascade;
drop table if exists public.table_reservations cascade;
drop table if exists public.reservation_options cascade;
drop table if exists public.review_likes cascade;
drop table if exists public.reviews cascade;
drop table if exists public.events cascade;
drop table if exists public.offers cascade;
drop table if exists public.gallery_items cascade;
drop table if exists public.gallery_categories cascade;
drop table if exists public.menu_items cascade;
drop table if exists public.menu_categories cascade;
drop table if exists public.journey_milestones cascade;
drop table if exists public.about_differences cascade;
drop table if exists public.about_philosophy_items cascade;
drop table if exists public.page_sections cascade;
drop table if exists public.site_settings cascade;

-- -----------------------------------------------------------------------------
-- 2. TABLES (SQL-standard bigint identity PKs, text, numeric, timestamptz)
-- -----------------------------------------------------------------------------

-- 2.1 Global Site Settings & Navigation
create table public.site_settings (
  id bigint generated always as identity primary key,
  slug text not null unique,
  brand_name_line1 text not null,
  brand_name_line2 text not null,
  brand_full_name text not null,
  tagline text not null,
  footer_description text not null,
  address_title text not null,
  address_line text not null,
  short_address text not null,
  phone_primary text not null,
  phone_secondary text not null,
  email_primary text not null,
  email_events text not null,
  opening_hours_label text not null,
  opening_hours_time text not null,
  opening_hours_days text not null,
  is_open_now boolean not null default true,
  open_status_label text not null,
  google_rating numeric(2,1) not null default 4.8,
  reviews_count_label text not null,
  google_review_url text not null,
  maps_url text not null,
  map_landmark_primary text not null,
  map_landmark_secondary text not null,
  instagram_handle text not null,
  instagram_url text not null,
  facebook_url text not null,
  twitter_url text not null,
  youtube_url text not null,
  copyright_text text not null,
  footer_note text not null,
  currency_symbol text not null default '₹',
  cta_button_label text not null default 'Visit Us',
  newsletter_title text not null,
  newsletter_subtitle text not null,
  newsletter_placeholder text not null,
  newsletter_button_label text not null,
  nav_items jsonb not null default '[]'::jsonb,
  value_strip jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- 2.2 Dynamic Page Content (Hero, Feature Strips, Floating Cards, CTA Banners)
create table public.page_sections (
  id bigint generated always as identity primary key,
  page_slug text not null unique,
  eyebrow text not null,
  headline_regular text not null,
  headline_accent text not null,
  headline_suffix text not null default '',
  subtitle text not null,
  hero_image_url text not null,
  secondary_image_url text,
  badge_title text,
  badge_subtitle text,
  extra_data jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

-- 2.3 About Page — Philosophy Pillars & Photos
create table public.about_philosophy_items (
  id bigint generated always as identity primary key,
  step_number text not null,
  title text not null,
  subtitle text not null,
  image_url text not null,
  sort_order integer not null default 0
);

-- 2.4 About Page — What Makes Us Different
create table public.about_differences (
  id bigint generated always as identity primary key,
  icon_name text not null,
  title text not null,
  subtitle text not null,
  sort_order integer not null default 0
);

-- 2.5 About Page — Journey Timeline
create table public.journey_milestones (
  id bigint generated always as identity primary key,
  year_label text not null,
  title text not null,
  description text not null,
  icon_name text not null,
  sort_order integer not null default 0
);

-- 2.6 Menu Categories
create table public.menu_categories (
  id bigint generated always as identity primary key,
  slug text not null unique,
  name text not null,
  icon_name text not null,
  sort_order integer not null default 0,
  is_active boolean not null default true
);

-- 2.7 Menu Items
create table public.menu_items (
  id bigint generated always as identity primary key,
  category_slug text not null references public.menu_categories(slug) on update cascade on delete restrict,
  name text not null,
  description text not null,
  price numeric(10,2) not null check (price >= 0),
  rating numeric(2,1) not null default 4.8 check (rating >= 0 and rating <= 5),
  badge_text text,
  image_url text not null,
  is_veg boolean not null default true,
  is_featured boolean not null default false,
  is_available boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

-- 2.8 Gallery Categories
create table public.gallery_categories (
  id bigint generated always as identity primary key,
  slug text not null unique,
  name text not null,
  sort_order integer not null default 0
);

-- 2.9 Gallery Items
create table public.gallery_items (
  id bigint generated always as identity primary key,
  category_slug text not null references public.gallery_categories(slug) on update cascade on delete restrict,
  title text not null,
  subtitle text not null,
  image_url text not null,
  layout_slot text not null default 'standard_bottom'
    check (layout_slot in ('featured_left', 'tall_top', 'standard_bottom')),
  sort_order integer not null default 0,
  is_active boolean not null default true
);

-- 2.10 Offers & Combos
create table public.offers (
  id bigint generated always as identity primary key,
  badge_text text not null,
  title text not null,
  description text not null,
  original_price numeric(10,2),
  offer_price numeric(10,2),
  price_label text,
  savings_badge text,
  footnote_text text,
  promo_code text,
  image_url text not null,
  is_featured boolean not null default false,
  is_active boolean not null default true,
  sort_order integer not null default 0
);

-- 2.11 Events & Private Gatherings Cards
create table public.events (
  id bigint generated always as identity primary key,
  card_style text not null check (card_style in ('photo_dark', 'celebrate_light', 'forest_solid')),
  eyebrow text not null,
  title text not null,
  description text not null,
  schedule_pill text,
  highlights jsonb not null default '[]'::jsonb,
  cta_label text,
  image_url text,
  sort_order integer not null default 0,
  is_active boolean not null default true
);

-- 2.12 Guest Reviews & Likes
create table public.reviews (
  id bigint generated always as identity primary key,
  guest_name text not null,
  initials text not null,
  avatar_bg_hex text not null default '#C48E6A',
  guest_role text not null default 'Guest',
  visit_label text not null default 'Visited recently',
  rating integer not null check (rating between 1 and 5),
  comment text not null,
  posted_ago_label text not null default 'Just now',
  tag_label text not null default 'Ambience',
  photo_url text,
  source text not null default 'google',
  is_approved boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.review_likes (
  id bigint generated always as identity primary key,
  review_id bigint not null references public.reviews(id) on delete cascade,
  created_at timestamptz not null default now()
);

-- 2.13 Dynamic Form Options (Time Slots, Seating Preferences, Occasions, Contact Subjects)
create table public.reservation_options (
  id bigint generated always as identity primary key,
  option_type text not null
    check (option_type in ('time_slot', 'seating', 'occasion', 'contact_subject')),
  label text not null,
  icon_name text,
  is_default boolean not null default false,
  sort_order integer not null default 0,
  is_active boolean not null default true
);

-- 2.14 User Submissions: Table Reservations
create table public.table_reservations (
  id bigint generated always as identity primary key,
  reservation_date date not null,
  time_slot text not null,
  guests_count integer not null check (guests_count between 1 and 30),
  seating_preference text not null,
  guest_name text not null,
  phone_number text not null,
  occasion text,
  quiet_corner boolean not null default false,
  status text not null default 'confirmed',
  created_at timestamptz not null default now()
);

-- 2.15 User Submissions: Contact Messages
create table public.contact_messages (
  id bigint generated always as identity primary key,
  name text not null,
  phone text,
  email text not null,
  subject text not null,
  message text not null,
  agreed_to_contact boolean not null default true,
  created_at timestamptz not null default now()
);

-- 2.16 User Submissions: Newsletter Subscribers
create table public.newsletter_subscribers (
  id bigint generated always as identity primary key,
  email text not null unique,
  created_at timestamptz not null default now()
);

-- 2.17 User Submissions: Café Orders (from Menu / Offers cart)
create table public.orders (
  id bigint generated always as identity primary key,
  customer_name text not null,
  phone_number text not null,
  order_type text not null default 'Dine In',
  promo_code text,
  subtotal numeric(10,2) not null check (subtotal >= 0),
  discount numeric(10,2) not null default 0 check (discount >= 0),
  total numeric(10,2) not null check (total >= 0),
  items jsonb not null default '[]'::jsonb,
  status text not null default 'received',
  created_at timestamptz not null default now()
);

-- -----------------------------------------------------------------------------
-- 3. INDEXES (Foreign keys & common filter/sort paths)
-- -----------------------------------------------------------------------------
create index menu_items_category_sort_idx on public.menu_items (category_slug, sort_order);
create index menu_items_available_idx on public.menu_items (is_available, is_veg);
create index gallery_items_category_sort_idx on public.gallery_items (category_slug, sort_order);
create index offers_active_sort_idx on public.offers (is_active, sort_order);
create index events_active_sort_idx on public.events (is_active, sort_order);
create index reviews_approved_created_idx on public.reviews (is_approved, created_at desc);
create index review_likes_review_id_idx on public.review_likes (review_id);
create index reservation_options_type_sort_idx on public.reservation_options (option_type, sort_order);
create index table_reservations_date_idx on public.table_reservations (reservation_date desc);

-- -----------------------------------------------------------------------------
-- 4. ROW LEVEL SECURITY (RLS) & EXPLICIT DATA API GRANTS
-- -----------------------------------------------------------------------------
grant usage on schema public to anon, authenticated;

-- Public read-only catalog & CMS tables
grant select on
  public.site_settings,
  public.page_sections,
  public.about_philosophy_items,
  public.about_differences,
  public.journey_milestones,
  public.menu_categories,
  public.menu_items,
  public.gallery_categories,
  public.gallery_items,
  public.offers,
  public.events,
  public.reservation_options
to anon, authenticated;

-- Public read + submit tables
grant select, insert on public.reviews to anon, authenticated;
grant select, insert on public.review_likes to anon, authenticated;

-- Public submit-only tables (guests can submit; rows stay private from public reads)
grant insert on
  public.table_reservations,
  public.contact_messages,
  public.newsletter_subscribers,
  public.orders
to anon, authenticated;

-- Grant identity sequence usage for inserts
grant usage, select on all sequences in schema public to anon, authenticated;

-- Enable RLS on EVERY exposed table
alter table public.site_settings enable row level security;
alter table public.page_sections enable row level security;
alter table public.about_philosophy_items enable row level security;
alter table public.about_differences enable row level security;
alter table public.journey_milestones enable row level security;
alter table public.menu_categories enable row level security;
alter table public.menu_items enable row level security;
alter table public.gallery_categories enable row level security;
alter table public.gallery_items enable row level security;
alter table public.offers enable row level security;
alter table public.events enable row level security;
alter table public.reviews enable row level security;
alter table public.review_likes enable row level security;
alter table public.reservation_options enable row level security;
alter table public.table_reservations enable row level security;
alter table public.contact_messages enable row level security;
alter table public.newsletter_subscribers enable row level security;
alter table public.orders enable row level security;

-- Read policies (TO anon, authenticated)
create policy "Public read site_settings" on public.site_settings
  for select to anon, authenticated using (true);

create policy "Public read page_sections" on public.page_sections
  for select to anon, authenticated using (true);

create policy "Public read about_philosophy_items" on public.about_philosophy_items
  for select to anon, authenticated using (true);

create policy "Public read about_differences" on public.about_differences
  for select to anon, authenticated using (true);

create policy "Public read journey_milestones" on public.journey_milestones
  for select to anon, authenticated using (true);

create policy "Public read menu_categories" on public.menu_categories
  for select to anon, authenticated using (is_active = true);

create policy "Public read menu_items" on public.menu_items
  for select to anon, authenticated using (is_available = true);

create policy "Public read gallery_categories" on public.gallery_categories
  for select to anon, authenticated using (true);

create policy "Public read gallery_items" on public.gallery_items
  for select to anon, authenticated using (is_active = true);

create policy "Public read offers" on public.offers
  for select to anon, authenticated using (is_active = true);

create policy "Public read events" on public.events
  for select to anon, authenticated using (is_active = true);

create policy "Public read approved reviews" on public.reviews
  for select to anon, authenticated using (is_approved = true);

create policy "Public submit reviews" on public.reviews
  for insert to anon, authenticated
  with check (
    char_length(trim(guest_name)) >= 2
    and char_length(trim(comment)) >= 5
    and rating between 1 and 5
  );

create policy "Public read review_likes" on public.review_likes
  for select to anon, authenticated using (true);

create policy "Public add review_likes" on public.review_likes
  for insert to anon, authenticated with check (review_id is not null);

create policy "Public read reservation_options" on public.reservation_options
  for select to anon, authenticated using (is_active = true);

create policy "Public submit table_reservations" on public.table_reservations
  for insert to anon, authenticated
  with check (
    char_length(trim(guest_name)) >= 2
    and char_length(trim(phone_number)) >= 6
    and guests_count between 1 and 30
  );

create policy "Public submit contact_messages" on public.contact_messages
  for insert to anon, authenticated
  with check (
    char_length(trim(name)) >= 2
    and char_length(trim(email)) >= 5
    and char_length(trim(message)) >= 3
  );

create policy "Public submit newsletter_subscribers" on public.newsletter_subscribers
  for insert to anon, authenticated
  with check (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$');

create policy "Public submit orders" on public.orders
  for insert to anon, authenticated
  with check (
    char_length(trim(customer_name)) >= 2
    and char_length(trim(phone_number)) >= 6
    and total >= 0
  );

-- -----------------------------------------------------------------------------
-- 5. SEED DATA (Matches every single screen pin-to-pin)
-- -----------------------------------------------------------------------------

-- 5.1 Site Settings
insert into public.site_settings (
  slug, brand_name_line1, brand_name_line2, brand_full_name, tagline,
  footer_description, address_title, address_line, short_address,
  phone_primary, phone_secondary, email_primary, email_events,
  opening_hours_label, opening_hours_time, opening_hours_days,
  is_open_now, open_status_label, google_rating, reviews_count_label,
  google_review_url, maps_url, map_landmark_primary, map_landmark_secondary,
  instagram_handle, instagram_url, facebook_url, twitter_url, youtube_url,
  copyright_text, footer_note, currency_symbol, cta_button_label,
  newsletter_title, newsletter_subtitle, newsletter_placeholder, newsletter_button_label,
  nav_items, value_strip
) values (
  'default',
  'LOCAL',
  'NARRATIVE',
  'Local Narrative Café',
  'CAFÉ • KITCHEN • COMMUNITY',
  'A cozy escape in the heart of the city — where coffee, food and community come together.',
  'Local Narrative Café',
  'RR Gardens, Plot No. 69, High School Rd, opp. Lahari Hospital, Patamata, Guru Nanak Colony, Vijayawada, Andhra Pradesh 520007',
  'RR Gardens, Plot No. 69, High School Rd, opp. Lahari Hospital, Patamata, Guru Nanak Colony, Vijayawada, Andhra Pradesh 520007',
  '+91 91213 11663',
  '',
  'hello@localnarrative.cafe',
  'events@localnarrative.cafe',
  'Open Daily',
  '8 AM – 10 PM',
  'Mon – Sun • 8 AM – 10 PM',
  true,
  'Open Now',
  4.8,
  '500+ reviews',
  'https://maps.app.goo.gl/EV9fvNPVBM8dbgW8A',
  'https://maps.app.goo.gl/EV9fvNPVBM8dbgW8A',
  'High School Rd',
  'Opp. Lahari Hospital',
  '@localnarrative.cafe',
  'https://instagram.com/localnarrative.cafe',
  'https://facebook.com/localnarrative.cafe',
  'https://x.com/localnarrative',
  'https://youtube.com/@localnarrative',
  '© 2025 Local Narrative Café. All rights reserved.',
  'Developed by Thirumani IT Solutions',
  '₹',
  'Visit Us',
  'Stay in the loop.',
  'Get updates, new menus & events.',
  'Your email address',
  'Subscribe',
  '[
    {"slug": "home", "label": "Home"},
    {"slug": "about", "label": "About"},
    {"slug": "menu", "label": "Menu"},
    {"slug": "gallery", "label": "Gallery"},
    {"slug": "offers", "label": "Offers & Events"},
    {"slug": "reviews", "label": "Reviews"},
    {"slug": "contact", "label": "Contact"}
  ]'::jsonb,
  '[
    {"icon": "coffee", "title": "Freshly Brewed Coffee", "subtitle": "Beans sourced locally"},
    {"icon": "leaf", "title": "Farm-Fresh Food", "subtitle": "Made with love"},
    {"icon": "heart", "title": "Warm Ambience", "subtitle": "Indoor & outdoor seating"},
    {"icon": "community", "title": "Community First", "subtitle": "Events & gatherings"}
  ]'::jsonb
);

-- 5.2 Page Sections (All 8 routes)
insert into public.page_sections (
  page_slug, eyebrow, headline_regular, headline_accent, headline_suffix,
  subtitle, hero_image_url, secondary_image_url, badge_title, badge_subtitle, extra_data
) values
-- HOME
(
  'home',
  'CAFÉ • KITCHEN • COMMUNITY',
  'Where Coffee, Food &',
  'Stories Gather.',
  '',
  'Slow mornings in our lush green courtyard, locally roasted pours, farm-fresh sourdough plates and warm conversations — crafted fresh every day at Local Narrative.',
  'assets/images/courtyard_daylight.jpg',
  'assets/images/cafe_latte.jpg',
  '4.8',
  'Loved by our guests • 500+ reviews',
  '{
    "primary_cta": "Book a Table",
    "secondary_cta": "Explore Our Menu",
    "highlights": [
      {"icon": "coffee", "title": "Freshly Brewed", "subtitle": "Beans sourced locally"},
      {"icon": "leaf", "title": "The Green Courtyard", "subtitle": "Indoor & outdoor seating"},
      {"icon": "heart", "title": "Community First", "subtitle": "Events & gatherings"}
    ],
    "menu_section_eyebrow": "FRESH FROM OUR BAR & KITCHEN",
    "menu_section_title": "Guest Favourites",
    "menu_section_cta": "View Full Menu",
    "gallery_section_eyebrow": "INSIDE LOCAL NARRATIVE",
    "gallery_section_title": "Moments in the Courtyard",
    "gallery_section_cta": "Explore Gallery",
    "reviews_section_eyebrow": "CUSTOMER STORIES",
    "reviews_section_title": "Loved by Our Guests",
    "reviews_section_cta": "Read All Reviews"
  }'::jsonb
),
-- ABOUT
(
  'about',
  'ABOUT US — OUR STORY',
  'Rooted in Local,\nTold with',
  'Heart.',
  '',
  'Local Narrative began with a simple idea — that a café should feel like a story being shared. Ours is written every day in freshly brewed coffee, wholesome food, greenery, and the people who gather here.',
  'assets/images/cafe_exterior_night.jpg',
  'assets/images/courtyard_night.jpg',
  'Every cup has a local story behind it.',
  '— TEAM LOCAL NARRATIVE',
  '{
    "primary_cta": "Visit Us",
    "secondary_cta": "Explore Our Menu",
    "highlights": [
      {"icon": "coffee", "title": "Locally Sourced", "subtitle": "Beans, produce & partners"},
      {"icon": "leaf", "title": "Made Fresh Daily", "subtitle": "Wholesome, honest cooking"},
      {"icon": "heart", "title": "Community First", "subtitle": "A space for everyone"}
    ],
    "philosophy_eyebrow": "OUR PHILOSOPHY",
    "philosophy_title_regular": "More than a café,",
    "philosophy_title_accent": "a community corner.",
    "philosophy_body": "We believe in slow mornings, honest ingredients, and spaces that breathe. The terracotta walls, natural greens, and open courtyard are not just design — they are our way of bringing the warmth of home and the calm of nature into the heart of the city.",
    "difference_eyebrow": "WHAT MAKES US",
    "difference_title_regular": "The Local Narrative",
    "difference_title_accent": "Difference",
    "difference_subtitle": "From the way we brew to the way we welcome you — everything here is intentional.",
    "journey_eyebrow": "A JOURNEY IN THE MAKING",
    "visit_card_eyebrow": "VISIT US",
    "visit_card_title": "Come, Sit & Stay Awhile.",
    "visit_card_cta": "Get Directions",
    "visit_card_image_url": "assets/images/courtyard_night.jpg",
    "closing_quote": "“A place where every sip, every bite, and every conversation becomes part of a beautiful local story.”",
    "closing_quote_author": "LOCAL NARRATIVE FAMILY"
  }'::jsonb
),
-- MENU
(
  'menu',
  'CAFÉ • KITCHEN • COMMUNITY',
  'Our',
  'Menu',
  '',
  'Thoughtfully brewed coffee, farm-fresh plates & baked treats — crafted fresh every day, made to be savoured slowly.',
  'assets/images/courtyard_night.jpg',
  'assets/images/cafe_latte.jpg',
  '4.8',
  'Loved by our guests',
  '{
    "search_placeholder": "Search your craving...",
    "veg_filter_label": "Veg",
    "highlights": [
      {"icon": "coffee", "title": "Freshly Brewed", "subtitle": "Beans sourced locally"},
      {"icon": "leaf", "title": "Farm-Fresh Food", "subtitle": "Made with love"},
      {"icon": "heart", "title": "Warm Ambience", "subtitle": "Indoor & outdoor seating"}
    ],
    "combo_eyebrow": "PAIR IT PERFECTLY",
    "combo_title_regular": "Coffee + Croissant",
    "combo_title_accent": "Combo",
    "combo_subtitle": "Any hot coffee + butter croissant, made for slow mornings.",
    "combo_cta": "Explore Combos",
    "combo_price_badge": "₹260 only",
    "combo_image_url": "assets/images/butter_croissant.jpg",
    "info_card_services": "Dine In • Takeaway • Outdoor Seating",
    "info_card_cta": "View Full Menu"
  }'::jsonb
),
-- GALLERY
(
  'gallery',
  'CAFÉ • KITCHEN • COMMUNITY',
  'Our\nGallery',
  'Moments.',
  '',
  'A glimpse into our space, our craft, and the stories happening every day at Local Narrative — from slow mornings to warm evenings.',
  'assets/images/courtyard_night.jpg',
  null,
  null,
  null,
  '{
    "cta_eyebrow": "VISIT US",
    "cta_title_prefix": "Come, See &",
    "cta_title_accent": "Experience",
    "cta_title_suffix": "It Yourself.",
    "cta_button": "Plan Your Visit",
    "footer_privacy": "Privacy",
    "footer_instagram": "Instagram",
    "footer_back_to_top": "Back to Top ↑"
  }'::jsonb
),
-- OFFERS & EVENTS
(
  'offers',
  'CAFÉ • KITCHEN • COMMUNITY',
  'Offers &',
  'Events',
  '\nMade to Gather.',
  'From everyday coffee combos to soulful evenings and celebrations — there''s always a reason to come back to Local Narrative.',
  'assets/images/courtyard_night.jpg',
  null,
  'New Offers',
  'Every Friday',
  '{
    "primary_cta": "View Combos",
    "secondary_cta": "Book an Event",
    "highlights": [
      {"icon": "gift", "title": "Great Value", "subtitle": "Combos from ₹299"},
      {"icon": "music", "title": "Live Evenings", "subtitle": "Fri – Sun, 6 PM onwards"},
      {"icon": "cake", "title": "Private Celebrations", "subtitle": "Birthdays & meetups"}
    ],
    "promo_eyebrow": "This Week Only",
    "promo_title": "Flat 20% Off on Combos",
    "promo_code_prefix": "Use code:",
    "promo_code": "NARRATIVE20",
    "promo_copy_label": "Copy",
    "combos_eyebrow": "GOOD DEALS, GREAT DAYS",
    "combos_title": "Café Offers & Combos",
    "combos_subtitle": "Thoughtfully bundled favourites, crafted to share or savour solo.",
    "combos_cta": "View Full Menu"
  }'::jsonb
),
-- REVIEWS
(
  'reviews',
  'CUSTOMER STORIES',
  'Loved by Our\nGuests, Felt in',
  'Every Visit.',
  '',
  'Real words from real mornings, slow afternoons and cozy evenings at Local Narrative — where coffee, food and community come together.',
  'assets/images/cafe_exterior_night.jpg',
  'assets/images/cafe_latte.jpg',
  'Google Rating',
  'Loved by our guests • 500+ reviews',
  '{
    "highlights": [
      {"icon": "coffee", "title": "Great Coffee", "subtitle": "Freshly brewed daily"},
      {"icon": "leaf", "title": "Warm Ambience", "subtitle": "Indoor & outdoor seating"},
      {"icon": "heart", "title": "Local Community", "subtitle": "A place to belong"}
    ],
    "social_proof_title": "4.8 from 500+ reviews",
    "social_proof_subtitle": "Real people. Real stories.",
    "social_avatars": [
      "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=120&q=80",
      "https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=120&q=80",
      "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=120&q=80",
      "https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=120&q=80",
      "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=120&q=80",
      "https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=120&q=80"
    ],
    "overall_label": "OVERALL RATING",
    "overall_based_on": "Based on 500+ reviews",
    "rating_bars": [
      {"stars": 5, "percent": 0.86},
      {"stars": 4, "percent": 0.44},
      {"stars": 3, "percent": 0.20},
      {"stars": 2, "percent": 0.12},
      {"stars": 1, "percent": 0.08}
    ],
    "sidebar_quote": "“The coziest café in the city. My favourite corner for coffee and conversations.”",
    "sidebar_quote_author": "— A Regular Guest",
    "write_review_cta": "Write a Review",
    "banner_image_url": "assets/images/courtyard_night.jpg",
    "banner_title": "Come, Sit & Stay Awhile.",
    "banner_subtitle": "Your story could be next — share your experience with us.",
    "banner_right_regular": "Visited us recently?",
    "banner_right_accent": "Share your story.",
    "banner_primary_cta": "Leave a Review",
    "banner_secondary_cta": "View on Google"
  }'::jsonb
),
-- CONTACT
(
  'contact',
  'CAFÉ • KITCHEN • COMMUNITY',
  'Let''s Connect\n& Stay in',
  'Touch.',
  '',
  'We''d love to hear from you — whether it''s a question, a reservation, feedback, or just to say hello over coffee.',
  'assets/images/courtyard_night.jpg',
  'assets/images/courtyard_daylight.jpg',
  'We reply within a day',
  'Mon – Sun • 8 AM – 10 PM',
  '{
    "form_title": "Send us a Message",
    "form_subtitle": "Fill the form and we''ll get back to you shortly.",
    "name_label": "Your Name",
    "name_placeholder": "e.g. Aarav Sharma",
    "phone_label": "Phone Number",
    "phone_placeholder": "+91 91213 11663",
    "email_label": "Email Address",
    "email_placeholder": "you@example.com",
    "subject_label": "Subject",
    "message_label": "Your Message",
    "message_placeholder": "How can we help you?",
    "consent_label": "I agree to be contacted about my enquiry.",
    "submit_label": "Send Message",
    "response_note": "We usually respond within 24 hours.",
    "visit_title": "Visit Us",
    "address_heading": "Our Address",
    "call_heading": "Call Us",
    "email_heading": "Email Us",
    "hours_heading": "Opening Hours",
    "directions_cta": "Get Directions"
  }'::jsonb
),
-- BOOK A TABLE
(
  'book_table',
  'CAFÉ • KITCHEN • COMMUNITY',
  'Book a',
  'Table',
  '',
  'Reserve your corner in the green courtyard. Good coffee, wholesome food and calm conversations await.',
  'assets/images/courtyard_daylight.jpg',
  'assets/images/cafe_latte.jpg',
  'The Green Courtyard',
  'Outdoor seating • Daylight hours',
  '{
    "highlights": [
      {"icon": "leaf", "title": "Open Daily", "subtitle": "8 AM – 10 PM"},
      {"icon": "clock", "title": "Instant Confirmation", "subtitle": "Within minutes"},
      {"icon": "heart", "title": "Indoor & Outdoor", "subtitle": "Seating available"}
    ],
    "date_label": "Select Date",
    "time_label": "Select Time",
    "guests_label": "Number of Guests",
    "seating_label": "Seating Preference",
    "name_label": "Your Name",
    "name_placeholder": "e.g. Aarav Sharma",
    "phone_label": "Phone Number",
    "phone_placeholder": "+91 91213 11663",
    "occasion_label": "Occasion (Optional)",
    "occasion_placeholder": "Birthday, anniversary, casual catch-up...",
    "quiet_corner_label": "I''d like a quiet corner, if available",
    "submit_label": "Confirm Reservation",
    "cancellation_note": "Free cancellation up to 2 hours before your booking.",
    "rating_title": "Loved by our guests",
    "photo_caption": "Sunlit corners,\nperfect for calm conversations."
  }'::jsonb
);

-- 5.3 About Philosophy Pillars
insert into public.about_philosophy_items (step_number, title, subtitle, image_url, sort_order) values
('01', 'Sourced Locally', 'Supporting nearby farmers & roasters', 'assets/images/courtyard_night.jpg', 1),
('02', 'Crafted Thoughtfully', 'Coffee & kitchen, made with care', 'assets/images/cafe_latte.jpg', 2),
('03', 'Shared Warmly', 'Good conversations, every day', 'assets/images/courtyard_daylight.jpg', 3);

-- 5.4 About Differences (Dark Green Strip)
insert into public.about_differences (icon_name, title, subtitle, sort_order) values
('leaf', 'Farm-Fresh Ingredients', 'Fresh produce,\nlocal flavours', 1),
('coffee', 'Freshly Brewed Coffee', 'Beans sourced locally,\nroasted with care', 2),
('community', 'Warm Community', 'Indoor & outdoor\nseating for all', 3),
('sun_plant', 'Green, Open Spaces', 'Lush courtyards\n& calm corners', 4);

-- 5.5 Journey Milestones
insert into public.journey_milestones (year_label, title, description, icon_name, sort_order) values
('2023', 'The Idea', 'A small dream to create a calm, story-filled café.', 'sprout', 1),
('2024', 'Doors Open', 'Local Narrative welcomes its first guests in the city.', 'storefront', 2),
('2024', 'Growing Community', 'New brews, seasonal menus & courtyard evenings.', 'heart', 3),
('Today', 'Your Story Continues', 'Thank you for being part of our narrative.', 'coffee', 4);

-- 5.6 Menu Categories
insert into public.menu_categories (slug, name, icon_name, sort_order) values
('all', 'All', 'coffee', 1),
('coffee', 'Coffee', 'coffee', 2),
('cold-brews', 'Cold Brews', 'cold_brew', 3),
('all-day-food', 'All-Day Food', 'food', 4),
('light-bites', 'Light Bites', 'fries', 5),
('bakes-desserts', 'Bakes & Desserts', 'croissant', 6),
('shakes-coolers', 'Shakes & Coolers', 'shake', 7),
('combos', 'Combos', 'combo', 8);

-- 5.7 Menu Items (Exact 8 featured items matching screenshot + extra category items)
insert into public.menu_items (
  category_slug, name, description, price, rating, badge_text, image_url, is_veg, is_featured, sort_order
) values
('cold-brews', 'Signature Cold Brew', 'Slow-steeped, smooth & bold.', 180, 4.9, 'Bestseller',
 'assets/images/signature_cold_brew.jpg', true, true, 1),
('coffee', 'Café Latte', 'Rich espresso, silky steamed milk.', 160, 4.8, 'Bestseller',
 'assets/images/cafe_latte.jpg', true, true, 2),
('coffee', 'Cappuccino', 'Foamy, balanced & comforting.', 150, 4.7, 'Classic',
 'assets/images/cappuccino.jpg', true, true, 3),
('shakes-coolers', 'Cold Coffee Frappe', 'Blended thick, chocolatey & chilled.', 210, 4.8, 'Must Try',
 'assets/images/cold_coffee_frappe.jpg', true, true, 4),
('all-day-food', 'Grilled Paneer Sandwich', 'Smoky paneer, herb mayo, toasted sourdough.', 220, 4.8, 'Chef''s Pick',
 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=800&q=85', true, true, 5),
('bakes-desserts', 'Butter Croissant', 'Flaky, buttery & baked fresh daily.', 140, 4.9, 'Fresh Bake',
 'assets/images/butter_croissant.jpg', true, true, 6),
('light-bites', 'Peri Peri Fries', 'Crispy, tangy & tossed in peri peri spice.', 160, 4.6, 'Crowd Favourite',
 'assets/images/peri_peri_fries.jpg', true, true, 7),
('bakes-desserts', 'Chocolate Brownie', 'Warm, fudgy & served with vanilla scoop.', 190, 4.9, 'Must Try',
 'assets/images/chocolate_brownie.jpg', true, true, 8),
('combos', 'Coffee & Croissant Duo', 'Any Signature Cold Brew or Café Latte + Butter Croissant.', 249, 4.9, 'Combo Deal',
 'assets/images/butter_croissant.jpg', true, false, 9),
('combos', 'Brunch for Two', '2 Coffees + Grilled Paneer Sandwich + Peri Peri Fries.', 399, 4.9, 'For Two',
 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=800&q=85', true, false, 10);

-- 5.8 Gallery Categories
insert into public.gallery_categories (slug, name, sort_order) values
('all', 'All', 1),
('ambience', 'Ambience', 2),
('food-coffee', 'Food & Coffee', 3),
('people', 'People', 4),
('green-courtyard', 'The Green Courtyard', 5);

-- 5.9 Gallery Items (Exact 7 Bento Cards)
insert into public.gallery_items (
  category_slug, title, subtitle, image_url, layout_slot, sort_order
) values
('green-courtyard', 'The Green Courtyard', 'Evenings under lush greens & warm lights',
 'assets/images/courtyard_night.jpg', 'featured_left', 1),
('food-coffee', 'Crafted With Care', 'Freshly brewed, every pour.',
 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=900&q=85', 'tall_top', 2),
('food-coffee', 'Signature Cold Brew', 'Slow-steeped & bold.',
 'assets/images/signature_cold_brew.jpg', 'tall_top', 3),
('people', 'Good Company', 'Shared sips, shared stories.',
 'https://images.unsplash.com/photo-1529156069898-49953e39b3ac?auto=format&fit=crop&w=900&q=85', 'tall_top', 4),
('ambience', 'Indoor Seating', 'Quiet corners to sit & stay awhile.',
 'assets/images/courtyard_daylight.jpg', 'standard_bottom', 5),
('food-coffee', 'From Our Kitchen', 'Wholesome food, made with love.',
 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=900&q=85', 'standard_bottom', 6),
('ambience', 'Visit Us At Night', 'Open daily, 8 AM – 10 PM',
 'assets/images/cafe_exterior_night.jpg', 'standard_bottom', 7);

-- 5.10 Offers & Combos
insert into public.offers (
  badge_text, title, description, original_price, offer_price, price_label,
  savings_badge, footnote_text, promo_code, image_url, is_featured, sort_order
) values
('COFFEE COMBO', 'Coffee & Croissant Duo',
 'Any Signature Cold Brew or Café Latte + Butter Croissant.',
 320, 249, null, 'Save ₹71', null, 'NARRATIVE20',
 'assets/images/butter_croissant.jpg', true, 1),
('FOR TWO', 'Brunch for Two',
 '2 Coffees + Grilled Paneer Sandwich + Fries.',
 540, 399, null, 'Save ₹141', null, 'NARRATIVE20',
 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=800&q=85', true, 2),
('HAPPY HOURS', 'Evening Happy Hours',
 'Flat 25% off all coffees & snacks, 4 PM – 7 PM daily.',
 null, null, '25% OFF', null, 'Mon – Fri', 'HAPPY25',
 'assets/images/peri_peri_fries.jpg', true, 3),
('STUDENT SPECIAL', 'Study & Sip Deal',
 'Any coffee + sandwich + 2 hrs Wi-Fi seating.',
 360, 299, null, null, 'With Student ID', 'STUDY299',
 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=800&q=85', true, 4);

-- 5.11 Events Cards
insert into public.events (
  card_style, eyebrow, title, description, schedule_pill, highlights, cta_label, image_url, sort_order
) values
('photo_dark', 'LIVE AT LOCAL NARRATIVE', 'Live Music Evenings',
 'Unplugged sets, local artists & warm lights every weekend.',
 'Fri – Sun • 6 PM – 9 PM', '[]'::jsonb, null,
 'https://images.unsplash.com/photo-1511671782779-c97d3d27a1d4?auto=format&fit=crop&w=1000&q=85', 1),
('celebrate_light', 'CELEBRATE WITH US', 'Birthdays & Gatherings',
 'Book our green courtyard for birthdays, team catch-ups & intimate celebrations up to 30 guests.',
 null, '["Custom menu & décor", "Dedicated host", "Cake & personal touches"]'::jsonb,
 'Plan Your Event',
 'https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?auto=format&fit=crop&w=1000&q=85', 2),
('forest_solid', 'HOST AT LOCAL NARRATIVE', 'Your Story, Our Space.',
 'Intimate, green and made for good conversations. Let''s craft your perfect gathering together.',
 null, '[]'::jsonb, 'Enquire Now', null, 3);

-- 5.12 Guest Reviews (Exact 6 Cards matching Reviews screenshot)
insert into public.reviews (
  guest_name, initials, avatar_bg_hex, guest_role, visit_label, rating, comment,
  posted_ago_label, tag_label, photo_url, source, is_approved
) values
('Priya Sharma', 'PS', '#C88D72', 'Food Blogger', 'Visited last week', 5,
 '“The Green Courtyard at night is pure magic. The Signature Cold Brew is smooth, not too strong, and the ambience is so calm — perfect for working or catching up with friends.”',
 '2 days ago', 'Ambience',
 'assets/images/courtyard_night.jpg', 'google', true),
('Arjun R.', 'AR', '#7A8E6B', 'Regular Guest', 'Visited 2 weeks ago', 5,
 '“Best Café Latte in town! Rich, creamy and beautifully made. The staff is warm and the place truly feels local and homely. It has become my go-to morning spot.”',
 '1 week ago', 'Coffee',
 'assets/images/cafe_latte.jpg', 'google', true),
('Sneha Kulkarni', 'SK', '#D1A04D', 'Designer', 'Visited last month', 5,
 '“Tried the Grilled Paneer Sandwich and Butter Croissant — both were fresh, flavourful and generously portioned. Loved how thoughtfully everything is made here.”',
 '3 weeks ago', 'Food',
 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=400&q=80', 'google', true),
('Mohammed Faizan', 'MK', '#2B513A', 'Student', 'Visited last week', 5,
 '“A hidden gem! The daylight seating with all the greens is my favourite study corner. Fast Wi-Fi, great coffee and such a peaceful vibe. Highly recommended.”',
 '4 days ago', 'Seating',
 'assets/images/courtyard_daylight.jpg', 'google', true),
('Dr. Ananya Rao', 'DR', '#B76847', 'Visited with family', '', 5,
 '“We came for a casual family evening and stayed longer than planned. Warm lights, friendly service and delicious food — Local Narrative truly lives up to its name.”',
 '5 days ago', 'Service',
 'assets/images/cafe_exterior_night.jpg', 'google', true),
('Vikram Mehta', 'VK', '#3E654A', 'Entrepreneur', 'Visited 2 weeks ago', 5,
 '“Clean, aesthetic and soulful. You can tell care goes into every detail — from the brew to the interiors. The kind of place that makes you want to linger.”',
 '1 week ago', 'Vibe',
 'assets/images/cafe_exterior_night.jpg', 'google', true);

-- 5.13 Dynamic Form Options (Time Slots, Seating, Occasions, Contact Subjects)
insert into public.reservation_options (option_type, label, icon_name, is_default, sort_order) values
-- Time slots
('time_slot', '10:00 AM', null, false, 1),
('time_slot', '11:30 AM', null, false, 2),
('time_slot', '12:30 PM', null, true, 3),
('time_slot', '02:00 PM', null, false, 4),
('time_slot', '04:00 PM', null, false, 5),
('time_slot', '06:00 PM', null, false, 6),
('time_slot', '07:30 PM', null, false, 7),
('time_slot', '08:30 PM', null, false, 8),
-- Seating preferences
('seating', 'Outdoor Courtyard', 'leaf', true, 1),
('seating', 'Indoor', null, false, 2),
('seating', 'Window Side', null, false, 3),
-- Occasions
('occasion', 'Casual Catch-up', null, false, 1),
('occasion', 'Birthday Celebration', null, false, 2),
('occasion', 'Anniversary', null, false, 3),
('occasion', 'Work / Study Session', null, false, 4),
('occasion', 'Family Evening', null, false, 5),
-- Contact Subjects
('contact_subject', 'General Enquiry', null, true, 1),
('contact_subject', 'Table Reservation', null, false, 2),
('contact_subject', 'Private Events & Gatherings', null, false, 3),
('contact_subject', 'Catering & Custom Orders', null, false, 4),
('contact_subject', 'Feedback & Suggestions', null, false, 5);

commit;
