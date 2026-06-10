-- RPC function to check if a phone number is already registered.
-- Uses SECURITY DEFINER so anon users can call it during registration
-- without needing direct SELECT permission on the profiles table.
CREATE OR REPLACE FUNCTION public.check_phone_exists(phone_number text)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.profiles WHERE phone = phone_number
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.check_phone_exists(text) TO anon, authenticated;
