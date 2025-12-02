CREATE SCHEMA IF NOT EXISTS staging;

CREATE TABLE IF NOT EXISTS staging.listings (
    city_code           TEXT,
    listing_id          BIGINT,
    host_id             BIGINT,
    neighbourhood       TEXT,
    room_type           TEXT,
    accommodates        INT,
    bedrooms            NUMERIC,
    price               NUMERIC,
    minimum_nights      INT,
    number_of_reviews   INT,
    review_scores_rating NUMERIC,
    is_entire_home      BOOLEAN,
    load_ts             TIMESTAMP DEFAULT NOW()
);

TRUNCATE TABLE staging.listings;

INSERT INTO staging.listings (
    city_code,
    listing_id,
    host_id,
    neighbourhood,
    room_type,
    accommodates,
    bedrooms,
    price,
    minimum_nights,
    number_of_reviews,
    review_scores_rating,
    is_entire_home,
    load_ts
)
SELECT
    city_code,
    listing_id,
    host_id,
    trim(neighbourhood) AS neighbourhood,
    room_type,
    accommodates,
    bedrooms,
    CASE
        WHEN price_raw IS NULL OR price_raw = '' THEN NULL
        ELSE CAST(
            regexp_replace(price_raw, '[^0-9\.]', '', 'g')
            AS NUMERIC
        )
    END AS price,
    minimum_nights,
    number_of_reviews,
    review_scores_rating,
    CASE
        WHEN lower(room_type) LIKE 'entire%' THEN TRUE
        ELSE FALSE
    END AS is_entire_home,
    NOW() AS load_ts
FROM raw.listings;
