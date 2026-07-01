# Ranking Algorithms Integration Plan

## Goal

Provider discovery and job visibility should be relevant, fair, and resistant to paid manipulation. Paid promotion can improve visibility, but it must not outrank stronger organic matches such as availability, location, category fit, and service quality.

## Current State

### Provider Discovery

- `CatalogRepository.searchProviders` queries `provider_profiles` directly.
- Base ordering is one of `avg_rating`, `total_reviews`, or `total_jobs`.
- Active `provider_promotions` are fetched after the page is loaded.
- The app then reorders only the current page:
  1. available providers
  2. boosted providers
  3. original query order

Limitations:

- Promotion only affects the current page, not the full result set.
- Ranking logic lives in the client.
- Location and quality signals are not combined into a single explainable score.

### Job Visibility

- `JobRepository.getAvailableJobs` filters jobs by category, status, city, districts, urgency, and budget.
- Results are ordered by `created_at desc`.
- `getNearbyAvailableJobs` uses an RPC when available, but the general available jobs feed is still mostly recency based.

Limitations:

- New jobs can outrank better matching jobs.
- Distance, budget fit, urgency, and competition are not scored together.
- The algorithm is harder to tune because ranking is split across client and database code.

## Target Model

Ranking should be computed in Supabase RPCs so pagination, scoring, and filtering are consistent. The client should display ranked results and labels, not own ranking policy.

## Provider Promotion Ranking

### RPC

Create `public.search_providers_ranked(...)`.

Inputs:

- `p_query text`
- `p_category_id uuid`
- `p_city text`
- `p_district text`
- `p_min_rating numeric`
- `p_sort_by text`
- `p_limit int`
- `p_offset int`

Output fields match `ProviderSearchResult` plus ranking metadata:

- provider fields
- nested profile/category fields compatible with existing mapping
- `is_boosted boolean`
- `boost_end timestamptz`
- `ranking_score numeric`

### Scoring

Initial formula:

```text
ranking_score =
  availability_score      -- 30
+ promotion_score         -- 5
+ rating_score            -- up to 20
+ review_volume_score     -- up to 10
+ completed_jobs_score    -- up to 10
+ recency_tiebreaker      -- small stable tie-breaker
```

Rules:

- `verification_status = 'approved'` is mandatory.
- `is_available = true` outranks paid promotion.
- Promotion is active only when:
  - `status = 'active'`
  - `start_time <= now()`
  - `end_time > now()`
- Promotion must remain a limited boost.
- Search, category, city, district, and min rating filters stay hard filters.
- The UI displays `Öne Çıkan` when `is_boosted = true`.

## Job Visibility Ranking

### RPC

Create `public.get_ranked_available_jobs(...)`.

Inputs:

- `p_provider_id uuid`
- `p_category_id uuid`
- `p_city text`
- `p_districts text[]`
- `p_urgent_only boolean`
- `p_budget_min numeric`
- `p_budget_max numeric`
- `p_limit int`
- `p_offset int`

Output:

- job fields compatible with `Job.fromJson`
- optional ranking metadata may be included and ignored by older clients:
  - `visibility_score`
  - `distance_km`

### Scoring

Initial formula:

```text
visibility_score =
  category_match          -- hard filter
+ location_score          -- city/district/radius fit
+ urgency_score           -- urgent jobs
+ budget_fit_score        -- budget overlap
+ freshness_score         -- newer jobs
+ low_competition_score   -- fewer offers
```

Rules:

- Provider category must match.
- Jobs must be `pending` or `offered`.
- If provider city is known, same-city jobs rank higher.
- If provider working districts are known, matching districts rank higher.
- Budget overlap is preferred.
- Freshness is a tie-breaker, not the whole algorithm.

## Emergency Ranking

Emergency ranking remains separate:

- Proximity first.
- Eligibility and category must match.
- Paid promotion must not outrank nearer eligible emergency jobs.

## Integration Steps

1. Add database RPC migration for provider and job ranking.
2. Update `CatalogRepository.searchProviders` to use `search_providers_ranked` first and fallback to the existing query on missing RPC.
3. Update `JobRepository.getAvailableJobs` to use `get_ranked_available_jobs` first and fallback to the existing query.
4. Keep existing models backward compatible by ignoring extra score fields.
5. Add focused tests for RPC params and fallback behavior.
6. Run `flutter analyze`, focused tests, and full test suite when feasible.

## Acceptance Criteria

- Paid provider promotion appears as `Öne Çıkan`.
- A promoted unavailable provider does not outrank an available provider.
- Expired or future promotions do not affect ranking.
- Provider job feed no longer relies only on `created_at desc`.
- Same category, local, budget-compatible, fresh jobs rank higher.
- Emergency ranking stays distance-first.
