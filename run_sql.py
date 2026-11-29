import os
import sys
import psycopg2
from pathlib import Path

conn = psycopg2.connect(
    host=os.environ["DB_HOST"],
    port=os.environ["DB_PORT"],
    dbname=os.environ["DB_NAME"],
    user=os.environ["DB_USER"],
    password=os.environ["DB_PASSWORD"]
)

conn.autocommit = True

try:
    with conn.cursor() as cursor:
        for fichier in sys.argv[1:]:
            sql = Path(fichier).read_text(encoding="utf-8")
            cursor.execute(sql)
            print(f"Execution reussie : {fichier}")
finally:
    conn.close()