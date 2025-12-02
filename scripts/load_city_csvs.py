import os
import csv
from typing import Iterable

from scripts.db import bulk_insert

DATA_DIR = "/opt/airflow/data"


def _open_csv(path: str):
    return open(path, newline="", encoding="utf-8")


def _to_int(v):
    try:
        return int(v) if v not in (None, "") else None
    except ValueError:
        return None


def _to_float(v):
    try:
        return float(str(v).strip().replace(",", "")) if v not in (None, "") else None
    except ValueError:
        return None


def load_listings(city_code: str) -> None:
    path = os.path.join(DATA_DIR, city_code, "listings.csv")
    rows: list[list] = []

    with _open_csv(path) as f:
        reader = csv.DictReader(f)
        for r in reader:
            rows.append(
                [
                    city_code,
                    r.get("id"),
                    r.get("host_id"),
                    r.get("neighbourhood_cleansed") or r.get("neighbourhood"),
                    r.get("room_type"),
                    _to_int(r.get("accommodates")),
                    _to_float(r.get("bedrooms")),
                    r.get("price"),
                    _to_int(r.get("minimum_nights")),
                    _to_int(r.get("number_of_reviews")),
                    _to_float(r.get("review_scores_rating")),
                    _to_float(r.get("review_scores_accuracy")),
                    _to_float(r.get("review_scores_cleanliness")),
                    _to_float(r.get("review_scores_checkin")),
                    _to_float(r.get("review_scores_communication")),
                    _to_float(r.get("review_scores_location")),
                    _to_float(r.get("review_scores_value")),
                ]
            )

    columns = [
        "city_code",
        "listing_id",
        "host_id",
        "neighbourhood",
        "room_type",
        "accommodates",
        "bedrooms",
        "price_raw",
        "minimum_nights",
        "number_of_reviews",
        "review_scores_rating",
        "review_scores_accuracy",
        "review_scores_cleanliness",
        "review_scores_checkin",
        "review_scores_communication",
        "review_scores_location",
        "review_scores_value",
    ]

    bulk_insert("raw.listings", columns, rows)


def load_calendar(city_code: str) -> None:
    path = os.path.join(DATA_DIR, city_code, "calendar.csv")
    rows: list[list] = []

    with _open_csv(path) as f:
        reader = csv.DictReader(f)
        fieldnames = reader.fieldnames or []
        name_map = {name.lower().strip(): name for name in fieldnames}

        price_col = None
        for candidate in ("price", "adjusted_price"):
            if candidate in name_map:
                price_col = name_map[candidate]
                break

        for r in reader:
            price_val = r.get(price_col) if price_col else None

            rows.append(
                [
                    city_code,
                    r.get("listing_id"),
                    r.get("date"),
                    r.get("available"),
                    price_val,
                ]
            )

    columns = ["city_code", "listing_id", "date", "available", "price_raw"]
    bulk_insert("raw.calendar", columns, rows)


def load_reviews(city_code: str) -> None:
    path = os.path.join(DATA_DIR, city_code, "reviews.csv")
    rows: list[list] = []

    with _open_csv(path) as f:
        reader = csv.DictReader(f)
        for r in reader:
            rows.append(
                [
                    city_code,
                    r.get("listing_id"),
                    r.get("id"),
                    r.get("date"),
                    r.get("reviewer_id"),
                    r.get("reviewer_name"),
                    r.get("comments"),
                ]
            )

    columns = [
        "city_code",
        "listing_id",
        "review_id",
        "date",
        "reviewer_id",
        "reviewer_name",
        "comments",
    ]
    bulk_insert("raw.reviews", columns, rows)