-- =============================================================================
-- Supabase Seed Data
-- =============================================================================
-- Automatically loaded on: supabase db reset
--
-- This seed creates deterministic test data with fixed UUIDs for integration tests.
-- Test credentials:
--   Customer: e2e-customer@servio.test / Test1234!
--   Provider: e2e-provider@servio.test / Test1234!
--   Stranger: e2e-stranger@servio.test / Test1234!
-- =============================================================================

-- Ensure pgcrypto is available for crypt()
CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;

-- =============================================================================
-- Auth Users
-- =============================================================================
-- Email: e2e-customer@servio.test  Password: Test1234!
INSERT INTO auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  invited_at, confirmation_token, confirmation_sent_at, recovery_token,
  recovery_sent_at, email_change_token_new, email_change, email_change_sent_at,
  last_sign_in_at, raw_app_meta_data, raw_user_meta_data, is_super_admin,
  created_at, updated_at, phone, phone_confirmed_at, phone_change,
  phone_change_token, phone_change_sent_at, email_change_token_current,
  email_change_confirm_status, banned_until, reauthentication_token,
  reauthentication_sent_at, is_sso_user, deleted_at
) VALUES (
  '00000000-0000-0000-0000-000000000000',
  'e2e00000-0000-0000-0000-000000000001',
  'authenticated',
  'authenticated',
  'e2e-customer@servio.test',
  crypt('Test1234!', gen_salt('bf')),
  now(),
  NULL,
  '',
  NULL,
  '',
  NULL,
  '',
  '',
  NULL,
  NULL,
  '{"provider": "email", "providers": ["email"]}',
  '{}',
  NULL,
  now(),
  now(),
  NULL,
  NULL,
  '',
  '',
  NULL,
  '',
  0,
  NULL,
  '',
  NULL,
  FALSE,
  NULL
  )
ON CONFLICT (id) DO NOTHING;

-- Email: e2e-stranger@servio.test  Password: Test1234!
INSERT INTO auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  invited_at, confirmation_token, confirmation_sent_at, recovery_token,
  recovery_sent_at, email_change_token_new, email_change, email_change_sent_at,
  last_sign_in_at, raw_app_meta_data, raw_user_meta_data, is_super_admin,
  created_at, updated_at, phone, phone_confirmed_at, phone_change,
  phone_change_token, phone_change_sent_at, email_change_token_current,
  email_change_confirm_status, banned_until, reauthentication_token,
  reauthentication_sent_at, is_sso_user, deleted_at
) VALUES (
  '00000000-0000-0000-0000-000000000000',
  'e2e00000-0000-0000-0000-000000000003',
  'authenticated',
  'authenticated',
  'e2e-stranger@servio.test',
  crypt('Test1234!', gen_salt('bf')),
  now(),
  NULL,
  '',
  NULL,
  '',
  NULL,
  '',
  '',
  NULL,
  NULL,
  '{"provider": "email", "providers": ["email"]}',
  '{}',
  NULL,
  now(),
  now(),
  NULL,
  NULL,
  '',
  '',
  NULL,
  '',
  0,
  NULL,
  '',
  NULL,
  FALSE,
  NULL
  )
ON CONFLICT (id) DO NOTHING;

-- Email: e2e-provider@servio.test  Password: Test1234!
INSERT INTO auth.users (
  instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  invited_at, confirmation_token, confirmation_sent_at, recovery_token,
  recovery_sent_at, email_change_token_new, email_change, email_change_sent_at,
  last_sign_in_at, raw_app_meta_data, raw_user_meta_data, is_super_admin,
  created_at, updated_at, phone, phone_confirmed_at, phone_change,
  phone_change_token, phone_change_sent_at, email_change_token_current,
  email_change_confirm_status, banned_until, reauthentication_token,
  reauthentication_sent_at, is_sso_user, deleted_at
) VALUES (
  '00000000-0000-0000-0000-000000000000',
  'e2e00000-0000-0000-0000-000000000002',
  'authenticated',
  'authenticated',
  'e2e-provider@servio.test',
  crypt('Test1234!', gen_salt('bf')),
  now(),
  NULL,
  '',
  NULL,
  '',
  NULL,
  '',
  '',
  NULL,
  NULL,
  '{"provider": "email", "providers": ["email"]}',
  '{}',
  NULL,
  now(),
  now(),
  NULL,
  NULL,
  '',
  '',
  NULL,
  '',
  0,
  NULL,
  '',
  NULL,
  FALSE,
  NULL
  )
ON CONFLICT (id) DO NOTHING;

-- Add auth identities for all users so sign-in works
INSERT INTO auth.identities (
  provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at, id
) VALUES
  (
    'e2e00000-0000-0000-0000-000000000001',
    'e2e00000-0000-0000-0000-000000000001',
    json_build_object('sub', 'e2e00000-0000-0000-0000-000000000001', 'email', 'e2e-customer@servio.test'),
    'email',
    now(),
    now(),
    now(),
    gen_random_uuid()
  ),
  (
    'e2e00000-0000-0000-0000-000000000002',
    'e2e00000-0000-0000-0000-000000000002',
    json_build_object('sub', 'e2e00000-0000-0000-0000-000000000002', 'email', 'e2e-provider@servio.test'),
    'email',
    now(),
    now(),
    now(),
    gen_random_uuid()
  ),
  (
    'e2e00000-0000-0000-0000-000000000003',
    'e2e00000-0000-0000-0000-000000000003',
    json_build_object('sub', 'e2e00000-0000-0000-0000-000000000003', 'email', 'e2e-stranger@servio.test'),
    'email',
    now(),
    now(),
    now(),
    gen_random_uuid()
  )
ON CONFLICT DO NOTHING;

-- =============================================================================
-- Profiles
-- =============================================================================
INSERT INTO public.profiles (id, phone, full_name, avatar_url, role, district, city, is_active, created_at, updated_at)
VALUES
  ('e2e00000-0000-0000-0000-000000000001', '+905551110001', 'E2E Müşteri', NULL, 'customer', 'Kadıköy', 'İstanbul', true, now(), now()),
  ('e2e00000-0000-0000-0000-000000000002', '+905551110002', 'E2E Usta', NULL, 'provider', 'Üsküdar', 'İstanbul', true, now(), now()),
  ('e2e00000-0000-0000-0000-000000000003', '+905551110003', 'E2E Yabancı', NULL, 'customer', 'Beşiktaş', 'İstanbul', true, now(), now())
ON CONFLICT (id) DO NOTHING;

-- =============================================================================
-- Categories
-- =============================================================================
INSERT INTO public.categories (id, name, slug, icon, parent_id, sort_order, is_active, created_at)
VALUES
  ('e2e00000-0000-0000-0000-000000000100', 'Tesisat', 'tesisat', NULL, NULL, 0, true, now())
ON CONFLICT (id) DO NOTHING;

-- =============================================================================
-- Provider Profiles
-- =============================================================================
INSERT INTO public.provider_profiles (id, profile_id, category_id, title, description, experience_years, is_verified, avg_rating, total_jobs, total_reviews, is_available, working_districts, created_at, updated_at)
VALUES
  ('e2e00000-0000-0000-0000-000000000010', 'e2e00000-0000-0000-0000-000000000002', 'e2e00000-0000-0000-0000-000000000100', 'E2E Test Ustası', 'Integration test provider', 5, true, 4.5, 10, 8, true, ARRAY['Kadıköy', 'Üsküdar'], now(), now())
ON CONFLICT (id) DO NOTHING;

-- =============================================================================
-- Job (accepted status — ready for chat)
-- =============================================================================
INSERT INTO public.jobs (id, customer_id, category_id, title, description, image_urls, district, city, address, latitude, longitude, status, preferred_date, budget_min, budget_max, is_urgent, created_at, updated_at)
VALUES
  ('e2e00000-0000-0000-0000-000000000200', 'e2e00000-0000-0000-0000-000000000001', 'e2e00000-0000-0000-0000-000000000100', 'E2E Test İşi', 'Integration test job for chat', '{}', 'Kadıköy', 'İstanbul', 'Bağdat Caddesi No:1', 40.983, 29.046, 'accepted', NULL, 500, 1000, false, now(), now())
ON CONFLICT (id) DO NOTHING;

-- =============================================================================
-- Offer (accepted)
-- =============================================================================
INSERT INTO public.offers (id, job_id, provider_id, price, description, estimated_duration, status, created_at, updated_at)
VALUES
  ('e2e00000-0000-0000-0000-000000000300', 'e2e00000-0000-0000-0000-000000000200', 'e2e00000-0000-0000-0000-000000000010', 750, 'Integration test offer', '2 saat', 'accepted', now(), now())
ON CONFLICT (id) DO NOTHING;
