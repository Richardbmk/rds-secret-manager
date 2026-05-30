import csv
import json
import os
import pymysql

DB_HOST = os.environ['DB_HOST']
DB_USER = os.environ['DB_USER']
DB_PASSWORD = os.environ['DB_PASSWORD']
DB_NAME = os.environ['DB_NAME']
CSV_FILE = os.environ.get("CSV_FILE", "sample_data.csv")

def lambda_handler(event, context):
    csv_path = os.path.join(os.path.dirname(__file__), CSV_FILE)

    connection = pymysql.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASSWORD,
        database=DB_NAME,
        autocommit=False,
    )

    inserted_rows = 0

    try:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                CREATE TABLE IF NOT EXISTS users (
                    id INT AUTO_INCREMENT PRIMARY KEY,
                    name VARCHAR(100) NOT NULL,
                    email VARCHAR(255) NOT NULL,
                    city VARCHAR(100) NOT NULL
                )
                """
            )

            with open(csv_path, newline="", encoding="utf-8") as csv_file:
                reader = csv.DictReader(csv_file)
                rows = [
                    (row["name"], row["email"], row["city"])
                    for row in reader
                ]
    
            if rows:
                cursor.executemany(
                    """
                    INSERT INTO users (name, email, city)
                    VALUES (%s, %s, %s)
                    """,
                    rows,
                )
                inserted_rows = cursor.rowcount

        connection.commit()

    except Exception as exc:
        connection.rollback()
        return {
            "statusCode": 500,
            "headers": {"Content-Type": "application/json"},
            "body": json.dumps(
                {
                    "message": "CSV import failed",
                    "error": str(exc),
                }
            ),
        }

    finally:
        connection.close()

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps(
            {
                "message": "CSV import completed",
                "csv_file": CSV_FILE,
                "inserted_rows": inserted_rows,
            }
        ),
    }