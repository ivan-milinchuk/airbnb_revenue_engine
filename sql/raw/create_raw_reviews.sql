CREATE TABLE IF NOT EXISTS raw.reviews (
    city_code     TEXT NOT NULL,
    listing_id    BIGINT,
    review_id     BIGINT,
    date          DATE,
    reviewer_id   BIGINT,
    reviewer_name TEXT,
    comments      TEXT,
    load_ts       TIMESTAMP DEFAULT NOW()
);