CREATE TABLE IF NOT EXISTS mart.listing_kpi_30d (
    city_code              TEXT,
    listing_id             BIGINT,
    start_date             DATE,
    end_date               DATE,
    nights_booked_30d      INT,
    nights_available_30d   INT,
    occupancy_rate_30d     NUMERIC,
    revenue_30d            NUMERIC,
    adr_30d                NUMERIC,
    neighbourhood          TEXT,
    room_type              TEXT,
    accommodates           INT,
    bedrooms               NUMERIC
);

TRUNCATE TABLE mart.listing_kpi_30d;

WITH bounds AS (
    SELECT
        city_code,
        (max(date) - INTERVAL '29 days')::date AS start_date,
        max(date)::date AS end_date
    FROM staging.calendar_enriched
    GROUP BY city_code
),
base AS (
    SELECT
        c.city_code,
        c.listing_id,
        c.date,
        c.is_booked,
        c.estimated_revenue,
        l.neighbourhood,
        l.room_type,
        l.accommodates,
        l.bedrooms,
        b.start_date,
        b.end_date
    FROM staging.calendar_enriched c
    JOIN staging.listings l
      ON c.city_code = l.city_code
     AND c.listing_id = l.listing_id
    JOIN bounds b
      ON c.city_code = b.city_code
    WHERE c.date BETWEEN b.start_date AND b.end_date
)
INSERT INTO mart.listing_kpi_30d (
    city_code,
    listing_id,
    start_date,
    end_date,
    nights_booked_30d,
    nights_available_30d,
    occupancy_rate_30d,
    revenue_30d,
    adr_30d,
    neighbourhood,
    room_type,
    accommodates,
    bedrooms
)
SELECT
    city_code,
    listing_id,
    min(start_date) AS start_date,
    min(end_date)   AS end_date,
    SUM(CASE WHEN is_booked THEN 1 ELSE 0 END)           AS nights_booked_30d,
    COUNT(*)                                            AS nights_available_30d,
    CASE
        WHEN COUNT(*) > 0 THEN
            SUM(CASE WHEN is_booked THEN 1 ELSE 0 END)::NUMERIC / COUNT(*)
        ELSE 0
    END                                                 AS occupancy_rate_30d,
    SUM(estimated_revenue)                              AS revenue_30d,
    CASE
        WHEN SUM(CASE WHEN is_booked THEN 1 ELSE 0 END) > 0 THEN
            SUM(estimated_revenue)
            / SUM(CASE WHEN is_booked THEN 1 ELSE 0 END)
        ELSE NULL
    END                                                 AS adr_30d,
    MAX(neighbourhood)                                  AS neighbourhood,
    MAX(room_type)                                      AS room_type,
    MAX(accommodates)                                   AS accommodates,
    MAX(bedrooms)                                       AS bedrooms
FROM base
GROUP BY city_code, listing_id;