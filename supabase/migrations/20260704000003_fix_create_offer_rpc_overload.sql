-- Fix create_offer RPC ambiguity for PostgREST.
--
-- The Flutter client sends p_price as a JSON number. With both numeric and
-- double precision overloads present, PostgREST cannot choose one and returns
-- PGRST203. Keep the newer double precision implementation, which includes
-- duplicate-offer prevention, and remove the older numeric overload.

begin;

drop function if exists public.create_offer(uuid, uuid, numeric, text, text);

grant execute on function public.create_offer(
  uuid,
  uuid,
  double precision,
  text,
  text
) to authenticated;

commit;
