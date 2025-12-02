CREATE TABLE IF NOT EXISTS raw.calendar (
    city_code   TEXT NOT NULL,
    listing_id  BIGINT,
    date        DATE,
    available   TEXT,
    price_raw   TEXT,
    load_ts     TIMESTAMP DEFAULT NOW()
);