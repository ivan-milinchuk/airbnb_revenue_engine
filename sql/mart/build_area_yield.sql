CREATE TABLE IF NOT EXISTS mart.area_yield (
    city_code                 TEXT,
    neighbourhood             TEXT,
    listings_count            INT,
    avg_occupancy_rate_30d    NUMERIC,
    avg_adr_30d               NUMERIC,
    avg_revenue_30d           NUMERIC,
    median_revenue_30d        NUMERIC,
    revenue_per_listing_30d   NUMERIC,
    revenue_per_bedroom_30d   NUMERIC
);

TRUNCATE TABLE mart.area_yield;

INSERT INTO mart.area_yield (
    city_code,
    neighbourhood,
    listings_count,
    avg_occupancy_rate_30d,
    avg_adr_30d,
    avg_revenue_30d,
    median_revenue_30d,
    revenue_per_listing_30d,
    revenue_per_bedroom_30d
)
SELECT
    city_code,
    neighbourhood,
    COUNT(*)                                              AS listings_count,
    AVG(occupancy_rate_30d)                              AS avg_occupancy_rate_30d,
    AVG(adr_30d)                                         AS avg_adr_30d,
    AVG(revenue_30d)                                     AS avg_revenue_30d,
    percentile_cont(0.5) WITHIN GROUP (ORDER BY revenue_30d)
                                                         AS median_revenue_30d,
    AVG(revenue_30d)                                     AS revenue_per_listing_30d,
    AVG(
        CASE
            WHEN bedrooms IS NOT NULL AND bedrooms > 0 THEN
                revenue_30d / bedrooms
            ELSE NULL
        END
    )                                                    AS revenue_per_bedroom_30d
FROM mart.listing_kpi_30d
GROUP BY city_code, neighbourhood;