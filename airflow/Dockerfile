FROM apache/airflow:3.4.0

RUN python -m venv /home/airflow/bi-venv

RUN /home/airflow/bi-venv/bin/pip install --no-cache-dir \
    pandas \
    sqlalchemy \
    pg8000 \
    psycopg2-binary \
    dbt-core==1.12.7 \
    dbt-postgres==1.11.0