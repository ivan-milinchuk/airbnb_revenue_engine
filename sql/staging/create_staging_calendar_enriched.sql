CREATE TABLE IF NOT EXISTS staging.calendar_enriched (
    city_code          TEXT,
    listing_id         BIGINT,
    date               DATE,
    is_booked          BOOLEAN,
    price              NUMERIC,
    estimated_revenue  NUMERIC,
    min_nights         INT,
    room_type          TEXT,
    neighbourhood      TEXT,
    load_ts            TIMESTAMP DEFAULT NOW()
);

TRUNCATE TABLE staging.calendar_enriched;

INSERT INTO staging.calendar_enriched (
    city_code,
    listing_id,
    date,
    is_booked,
    price,
    estimated_revenue,
    min_nights,
    room_type,
    neighbourhood,
    load_ts
)
SELECT
    c.city_code,
    c.listing_id,
    c.date,
    CASE
        WHEN lower(c.available) IN ('f', 'false', '0', 'no') THEN TRUE
        ELSE FALSE
    END AS is_booked,

    -- ціна за ніч: якщо в календарі раптом щось є – беремо, інакше price зі staging.listings
    COALESCE(
        CASE
            WHEN c.price_raw IS NOT NULL AND c.price_raw <> '' THEN
                CAST(regexp_replace(c.price_raw, '[^0-9\.]', '', 'g') AS NUMERIC)
            ELSE NULL
        END,
        l.price
    ) AS price,

    -- виручка за ніч: якщо заброньовано – беремо ціну (calendar або listings), інакше 0
    CASE
        WHEN lower(c.available) IN ('f', 'false', '0', 'no') THEN
            COALESCE(
                CASE
                    WHEN c.price_raw IS NOT NULL AND c.price_raw <> '' THEN
                        CAST(regexp_replace(c.price_raw, '[^0-9\.]', '', 'g') AS NUMERIC)
                    ELSE NULL
                END,
                l.price,
                0
            )
        ELSE 0
    END AS estimated_revenue,

    l.minimum_nights AS min_nights,
    l.room_type,
    l.neighbourhood,
    NOW() AS load_ts
FROM raw.calendar c
LEFT JOIN staging.listings l
  ON c.city_code = l.city_code
 AND c.listing_id = l.listing_id;