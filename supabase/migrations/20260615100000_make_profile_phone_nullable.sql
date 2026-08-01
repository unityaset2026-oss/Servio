-- Allow profiles to have no phone number initially (for OAuth sign-in)
ALTER TABLE public.profiles ALTER COLUMN phone DROP NOT NULL;
