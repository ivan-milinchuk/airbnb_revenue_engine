import psycopg2
from psycopg2.extras import execute_values


def get_connection():
    return psycopg2.connect(
        host="postgres",
        port=5432,
        dbname="str_db",
        user="str_user",
        password="str_password",
    )


def bulk_insert(table_name, columns, rows):
    if not rows:
        return

    conn = get_connection()
    try:
        with conn.cursor() as cur:
            query = f"INSERT INTO {table_name} ({', '.join(columns)}) VALUES %s"
            execute_values(cur, query, rows)
        conn.commit()
    finally:
        conn.close()