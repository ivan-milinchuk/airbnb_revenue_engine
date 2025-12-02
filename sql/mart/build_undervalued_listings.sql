CREATE TABLE IF NOT EXISTS mart.undervalued_listings (
    city_code              TEXT,
    listing_id             BIGINT,
    neighbourhood          TEXT,
    adr_30d                NUMERIC,
    occupancy_rate_30d     NUMERIC,
    revenue_30d            NUMERIC,
    review_scores_rating   NUMERIC,
    is_flagged_undervalued BOOLEAN
);

TRUNCATE TABLE mart.undervalued_listings;

WITH area_stats AS (
    SELECT
        city_code,
        neighbourhood,
        percentile_cont(0.5) WITHIN GROUP (ORDER BY occupancy_rate_30d) AS median_occupancy,
        percentile_cont(0.5) WITHIN GROUP (ORDER BY adr_30d)           AS median_adr
    FROM mart.listing_kpi_30d
    GROUP BY city_code, neighbourhood
),
base AS (
    SELECT
        k.city_code,
        k.listing_id,
        k.neighbourhood,
        k.adr_30d,
        k.occupancy_rate_30d,
        k.revenue_30d,
        l.review_scores_rating,
        a.median_occupancy,
        a.median_adr
    FROM mart.listing_kpi_30d k
    JOIN staging.listings l
      ON k.city_code = l.city_code
     AND k.listing_id = l.listing_id
    JOIN area_stats a
      ON k.city_code = a.city_code
     AND k.neighbourhood = a.neighbourhood
)
INSERT INTO mart.undervalued_listings (
    city_code,
    listing_id,
    neighbourhood,
    adr_30d,
    occupancy_rate_30d,
    revenue_30d,
    review_scores_rating,
    is_flagged_undervalued
)
SELECT
    city_code,
    listing_id,
    neighbourhood,
    adr_30d,
    occupancy_rate_30d,
    revenue_30d,
    review_scores_rating,
    (
        occupancy_rate_30d >= median_occupancy
        AND adr_30d <= median_adr * 0.95
        AND review_scores_rating >= 4.5
    ) AS is_flagged_undervalued
FROM base;