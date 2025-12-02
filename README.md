# Short-Term Rental (STR) Revenue Engine – Airbnb data

End-to-end data engineering project for short-term rental (STR) / Airbnb-style data.

The pipeline:

- Loads multi-city CSV snapshots (Toronto, Vancouver, Montreal) into Postgres via Airflow.
- Uses a layered model: `raw` → `staging` → `mart`.
- Computes core STR metrics (occupancy, ADR, 30-day revenue).
- Builds city- and neighbourhood-level marts and flags **undervalued** listings.

---

## Stack

- Docker + docker-compose
- Apache Airflow (orchestration)
- PostgreSQL (warehouse)
- Python 3 (ingestion scripts)
- SQL (modeling)
- YAML config (`config/cities.yml`)

---

## Project layout

```text
.
├── dags/                   # Airflow DAGs (ingestion + transform)
│   ├── str_ingestion_dag.py
│   └── str_transform_dag.py
├── scripts/                # Python helpers for loading CSV into Postgres
│   ├── load_city_csvs.py
│   └── db.py
├── sql/
│   ├── staging/            # cleaning / enrichment SQL
│   └── mart/               # KPI, city comparison, undervalued logic
├── config/
│   └── cities.yml          # list of cities and local data paths
├── data/                   # local CSVs (not in git, use .gitkeep to keep dirs)
├── docker/
│   └── docker-compose.yml  # Airflow + Postgres stack
├── requirements.txt
└── README.md
```

---

## Data

The project expects InsideAirbnb-style CSVs for each city:

- `listings.csv`
- `calendar.csv`
- `reviews.csv`

Directory layout on disk (example):

```text
data/
  toronto/
    listings.csv
    calendar.csv
    reviews.csv
  vancouver/
    listings.csv
    calendar.csv
    reviews.csv
  montreal/
    listings.csv
    calendar.csv
    reviews.csv
```

CSV files themselves are **not** committed to git. Only the folder structure lives in the repo.
You can get the files [here](https://insideairbnb.com/get-the-data/)

---

## How to run

1. **Clone the repo**

   ```bash
   git clone git@github.com:<your-username>/str-airbnb-revenue-engine.git
   cd str-airbnb-revenue-engine
   ```

2. **(Optional) Create a virtualenv for local tooling**

   ```bash
   python -m venv .venv
   source .venv/bin/activate         # Linux/macOS
   # .venv\Scripts\activate        # Windows

   pip install --upgrade pip
   pip install -r requirements.txt
   ```

3. **Add data**

   Drop city CSVs into `data/<city>/` as described above.

4. **Start Docker stack**

   ```bash
   cd docker
   docker-compose up
   ```

5. **Open Airflow UI**

   - URL: <http://localhost:8080>
   - User: `admin`
   - Password: `admin`  *(dev only)*

6. **Run the DAGs**

   In Airflow:

   - Trigger **`str_ingestion_dag`**
     Loads CSVs into:

     - `raw.listings`
     - `raw.calendar`
     - `raw.reviews`

   - Trigger **`str_transform_dag`**
     Builds:

     - `staging.listings`
     - `staging.calendar_enriched`
     - `mart.listing_revenue_daily`
     - `mart.listing_kpi_30d`
     - `mart.area_yield`
     - `mart.city_comparison`
     - `mart.undervalued_listings`

---

## Tables & metrics

### Staging

- `staging.listings`
  - cleaned listing attributes (city, neighbourhood, room type, accommodates, bedrooms)
  - parsed nightly `price`
  - boolean flags (e.g. `is_entire_home`)

- `staging.calendar_enriched`
  - calendar joined with listings
  - `is_booked` derived from `available`
  - nightly `price` (from calendar if present, otherwise from listing)
  - nightly `estimated_revenue`
  - carries `room_type`, `neighbourhood`, `minimum_nights`

### Marts

- `mart.listing_revenue_daily`
  Daily grain revenue per listing.

- `mart.listing_kpi_30d`
  30-day KPIs per listing (per city):

  - `nights_booked_30d`
  - `nights_available_30d`
  - `occupancy_rate_30d`
  - `revenue_30d`
  - `adr_30d` (average daily rate)

- `mart.area_yield`
  Neighbourhood-level stats per city:

  - number of listings
  - average occupancy, ADR
  - revenue per listing over 30 days
  - mix of entire-home vs private-room listings

- `mart.city_comparison`
  Per-city summary:

  - `listings_count`
  - average occupancy / ADR / 30-day revenue
  - median 30-day revenue
  - mix of entire-home vs private-room listings

- `mart.undervalued_listings`
  Listing-level table that joins KPIs with neighbourhood medians and flags **undervalued** listings using conditions like:

  - occupancy >= neighbourhood median
  - ADR below neighbourhood median
  - good review scores

---

## Example queries

Connect to Postgres:

```bash
docker exec -it str_postgres psql -U str_user -d str_db
```

Then, for example:

```sql
-- Per-city comparison
SELECT * FROM mart.city_comparison;

-- Top neighbourhoods in Toronto by revenue per listing
SELECT *
FROM mart.area_yield
WHERE city_code = 'toronto'
ORDER BY revenue_per_listing_30d DESC
LIMIT 10;

-- Candidate undervalued listings in Montreal
SELECT *
FROM mart.undervalued_listings
WHERE city_code = 'montreal'
  AND is_flagged_undervalued
ORDER BY revenue_30d DESC
LIMIT 20;
```
