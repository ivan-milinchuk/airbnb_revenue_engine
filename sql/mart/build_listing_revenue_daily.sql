CREATE SCHEMA IF NOT EXISTS mart;

CREATE TABLE IF NOT EXISTS mart.listing_revenue_daily (
    city_code      TEXT,
    listing_id     BIGINT,
    date           DATE,
    is_booked      BOOLEAN,
    price          NUMERIC,
    daily_revenue  NUMERIC
);

TRUNCATE TABLE mart.listing_revenue_daily;

INSERT INTO mart.listing_revenue_daily (
    city_code,
    listing_id,
    date,
    is_booked,
    price,
    daily_revenue
)
SELECT
    city_code,
    listing_id,
    date,
    is_booked,
    price,
    estimated_revenue AS daily_revenue
FROM staging.calendar_enriched;