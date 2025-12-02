from __future__ import annotations

from datetime import datetime
from pathlib import Path

import yaml

from airflow import DAG
from airflow.operators.python import PythonOperator

from scripts.load_city_csvs import load_listings, load_calendar, load_reviews

CONFIG_PATH = Path("/opt/airflow/config/cities.yml")


def _load_cities():
    with CONFIG_PATH.open() as f:
        cfg = yaml.safe_load(f)
    return [c for c in cfg["cities"] if c.get("enabled", True)]


default_args = {
    "owner": "nastya",
    "depends_on_past": False,
    "retries": 1,
}

with DAG(
    dag_id="str_ingestion_dag",
    start_date=datetime(2024, 1, 1),
    schedule_interval=None,
    catchup=False,
    default_args=default_args,
    tags=["str", "ingestion"],
) as dag:
    cities = _load_cities()

    for city in cities:
        code = city["code"]

        load_listings_task = PythonOperator(
            task_id=f"load_listings_{code}",
            python_callable=load_listings,
            op_kwargs={"city_code": code},
        )

        load_calendar_task = PythonOperator(
            task_id=f"load_calendar_{code}",
            python_callable=load_calendar,
            op_kwargs={"city_code": code},
        )

        load_reviews_task = PythonOperator(
            task_id=f"load_reviews_{code}",
            python_callable=load_reviews,
            op_kwargs={"city_code": code},
        )

        load_listings_task >> load_calendar_task >> load_reviews_task