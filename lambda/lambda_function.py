import json
import requests
import pymysql
import datetime
import os

# --- MySQL connection parameters from environment variables ---
DB_HOST = os.environ['DB_HOST']
DB_USER = os.environ['DB_USER']
DB_PASSWORD = os.environ['DB_PASSWORD']
DB_NAME = os.environ['DB_NAME']

def lambda_handler(event, context):
    response = requests.get(os.environ['API_URL'])
    joke = response.json().get("value", "No joke found.")

    # --- Connect to MySQL database ---
    connection = pymysql.connect(
        host=DB_HOST,
        user=DB_USER,
        password=DB_PASSWORD,
        database=DB_NAME
    )

    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT NOW()")
            result = cursor.fetchone()
            dt_str = result[0].strftime("%Y-%m-%d %H:%M:%S")
            print("Database time:", dt_str)
    finally:
        connection.close()

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({
            "joke": joke,
            "database_time": dt_str,
            
        })
    }
