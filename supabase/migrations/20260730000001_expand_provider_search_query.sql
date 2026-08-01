begin;

create or replace function public.search_providers_ranked(
  p_query text default null,
  p_category_id uuid default null,
  p_city text default null,
  p_district text default null,
  p_min_rating numeric default null,
  p_sort_by text default 'rating',
  p_limit integer default 20,
  p_offset integer default 0
)
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  v_limit integer := least(greatest(coalesce(p_limit, 20), 1), 50);
  v_offset integer := greatest(coalesce(p_offset, 0), 0);
  v_query text := nullif(btrim(p_query), '');
  result jsonb;
begin
  select coalesce(
    jsonb_agg(
      to_jsonb(r)
      order by
        r.is_available desc,
        r.ranking_score desc,
        case
          when p_sort_by = 'reviews' then coalesce(r.total_reviews, 0)::numeric
          when p_sort_by = 'jobs' then coalesce(r.total_jobs, 0)::numeric
          else coalesce(r.avg_rating, 0)::numeric
        end desc,
        r.created_at desc
    ),
    '[]'::jsonb
  )
  into result
  from (
    select
      pp.id,
      pp.profile_id,
      pp.title,
      pp.description,
      pp.avg_rating,
      pp.total_reviews,
      pp.total_jobs,
      pp.is_available,
      pp.created_at,
      jsonb_build_object(
        'full_name', pr.full_name,
        'phone', pr.phone,
        'avatar_url', pr.avatar_url,
        'city', pr.city,
        'district', pr.district,
        'latitude', pr.latitude,
        'longitude', pr.longitude
      ) as profile,
      jsonb_build_object('name', c.name) as categories,
      (promo.provider_id is not null) as is_boosted,
      promo.end_time as boost_end,
      (
        case when pp.is_available then 30 else 0 end +
        case when promo.provider_id is not null then 5 else 0 end +
        least(coalesce(pp.avg_rating, 0) * 4, 20) +
        least(coalesce(pp.total_reviews, 0)::numeric / 5, 10) +
        least(coalesce(pp.total_jobs, 0)::numeric / 10, 10) +
        greatest(
          0,
          1 - (extract(epoch from (now() - pp.created_at)) / 604800.0)
        )
      )::numeric(10, 3) as ranking_score
    from public.provider_profiles pp
    join public.profiles pr on pr.id = pp.profile_id
    join public.categories c on c.id = pp.category_id
    left join lateral (
      select provider_id, end_time
      from public.provider_promotions promo
      where promo.provider_id = pp.id
        and promo.promotion_type = 'profile_boost'
        and promo.status = 'active'
        and promo.start_time <= now()
        and promo.end_time > now()
      order by promo.end_time desc
      limit 1
    ) promo on true
    where pp.verification_status = 'approved'
      and (p_category_id is null or pp.category_id = p_category_id)
      and (p_city is null or btrim(p_city) = '' or pr.city = btrim(p_city))
      and (p_district is null or btrim(p_district) = '' or pr.district = btrim(p_district))
      and (p_min_rating is null or pp.avg_rating >= p_min_rating)
      and (
        v_query is null
        or pp.title ilike '%' || v_query || '%'
        or pp.description ilike '%' || v_query || '%'
        or pr.full_name ilike '%' || v_query || '%'
        or c.name ilike '%' || v_query || '%'
        or pr.city ilike '%' || v_query || '%'
        or pr.district ilike '%' || v_query || '%'
      )
    order by
      pp.is_available desc,
      ranking_score desc,
      case
        when p_sort_by = 'reviews' then coalesce(pp.total_reviews, 0)::numeric
        when p_sort_by = 'jobs' then coalesce(pp.total_jobs, 0)::numeric
        else coalesce(pp.avg_rating, 0)::numeric
      end desc,
      pp.created_at desc
    limit v_limit
    offset v_offset
  ) r;

  return result;
end;
$$;

grant execute on function public.search_providers_ranked(
  text,
  uuid,
  text,
  text,
  numeric,
  text,
  integer,
  integer
) to anon, authenticated;

commit;
