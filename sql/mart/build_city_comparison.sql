CREATE TABLE IF NOT EXISTS mart.city_comparison (
    city_code               TEXT,
    listings_count          INT,
    avg_occupancy_rate_30d  NUMERIC,
    avg_adr_30d             NUMERIC,
    avg_revenue_30d         NUMERIC,
    median_revenue_30d      NUMERIC,
    share_entire_home       NUMERIC,
    share_private_room      NUMERIC
);

TRUNCATE TABLE mart.city_comparison;

WITH base AS (
    SELECT *
    FROM mart.listing_kpi_30d
),
room_counts AS (
    SELECT
        city_code,
        COUNT(*) FILTER (WHERE lower(room_type) LIKE 'entire%')::NUMERIC  AS entire_home_count,
        COUNT(*) FILTER (WHERE lower(room_type) LIKE 'private%')::NUMERIC AS private_room_count,
        COUNT(*)::NUMERIC                                                 AS total_count
    FROM base
    GROUP BY city_code
)
INSERT INTO mart.city_comparison (
    city_code,
    listings_count,
    avg_occupancy_rate_30d,
    avg_adr_30d,
    avg_revenue_30d,
    median_revenue_30d,
    share_entire_home,
    share_private_room
)
SELECT
    b.city_code,
    COUNT(*)                                                    AS listings_count,
    AVG(b.occupancy_rate_30d)                                   AS avg_occupancy_rate_30d,
    AVG(b.adr_30d)                                              AS avg_adr_30d,
    AVG(b.revenue_30d)                                          AS avg_revenue_30d,
    percentile_cont(0.5) WITHIN GROUP (ORDER BY b.revenue_30d)  AS median_revenue_30d,
    CASE
        WHEN r.total_count > 0 THEN r.entire_home_count / r.total_count
        ELSE NULL
    END                                                         AS share_entire_home,
    CASE
        WHEN r.total_count > 0 THEN r.private_room_count / r.total_count
        ELSE NULL
    END                                                         AS share_private_room
FROM base b
JOIN room_counts r
  ON b.city_code = r.city_code
GROUP BY
    b.city_code,
    r.entire_home_count,
    r.private_room_count,
    r.total_count;