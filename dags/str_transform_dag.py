from __future__ import annotations

from datetime import datetime
from pathlib import Path

from airflow import DAG
from airflow.providers.postgres.operators.postgres import PostgresOperator

SQL_DIR = Path("/opt/airflow/sql")

default_args = {
    "owner": "nastya",
    "depends_on_past": False,
    "retries": 1,
}

with DAG(
    dag_id="str_transform_dag",
    start_date=datetime(2024, 1, 1),
    schedule_interval=None,  #  You can make it regular
    catchup=False,
    default_args=default_args,
    tags=["str", "transform"],
    template_searchpath=[str(SQL_DIR)],
) as dag:

    raw_to_staging_listings = PostgresOperator(
        task_id="raw_to_staging_listings",
        postgres_conn_id="str_postgres",
        sql="staging/create_staging_listings.sql",
    )

    raw_to_staging_calendar = PostgresOperator(
        task_id="raw_to_staging_calendar",
        postgres_conn_id="str_postgres",
        sql="staging/create_staging_calendar_enriched.sql",
    )

    build_listing_revenue_daily = PostgresOperator(
        task_id="build_listing_revenue_daily",
        postgres_conn_id="str_postgres",
        sql="mart/build_listing_revenue_daily.sql",
    )

    build_listing_kpi_30d = PostgresOperator(
        task_id="build_listing_kpi_30d",
        postgres_conn_id="str_postgres",
        sql="mart/build_listing_kpi_30d.sql",
    )

    build_area_yield = PostgresOperator(
        task_id="build_area_yield",
        postgres_conn_id="str_postgres",
        sql="mart/build_area_yield.sql",
    )

    build_city_comparison = PostgresOperator(
        task_id="build_city_comparison",
        postgres_conn_id="str_postgres",
        sql="mart/build_city_comparison.sql",
    )

    build_undervalued_listings = PostgresOperator(
        task_id="build_undervalued_listings",
        postgres_conn_id="str_postgres",
        sql="mart/build_undervalued_listings.sql",
    )

    raw_to_staging_listings >> raw_to_staging_calendar >> build_listing_revenue_daily
    build_listing_revenue_daily >> build_listing_kpi_30d >> [
        build_area_yield,
        build_city_comparison,
    ]
    [build_area_yield, build_city_comparison] >> build_undervalued_listings