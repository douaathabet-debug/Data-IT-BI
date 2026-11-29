from datetime import datetime, timezone
from airflow.sdk import DAG
from airflow.providers.standard.operators.bash import BashOperator

PYTHON = "/home/airflow/bi-venv/bin/python"
DBT = "/home/airflow/bi-venv/bin/dbt"
PROJECT = "/opt/project"

DBT_CONFIG = (
    "--project-dir /opt/project/jobmarket_bi "
    "--profiles-dir /opt/project/airflow/dbt_config"
)

with DAG(
    dag_id="jobmarket_pipeline",
    description="Pipeline BI du marche de l'emploi Data IT",
    start_date=datetime(2026, 1, 1, tzinfo=timezone.utc),
    schedule=None,
    catchup=False,
    max_active_runs=1,
    tags=["BI", "ETL", "ELT", "DataWarehouse"]
) as dag:

    extract_transform = BashOperator(
        task_id="extract_transform",
        bash_command=f"{PYTHON} etl.py",
        cwd=PROJECT
    )

    load_data = BashOperator(
        task_id="load_data",
        bash_command=f"{PYTHON} load_data.py",
        cwd=PROJECT
    )

    run_dbt = BashOperator(
        task_id="run_dbt",
        bash_command=f"{DBT} run --select salaries_elt {DBT_CONFIG}",
        cwd=PROJECT
    )

    populate_warehouse = BashOperator(
        task_id="populate_warehouse",
        bash_command=(
            f"{PYTHON} run_sql.py "
            "create_dw.sql populate_dw.sql"
        ),
        cwd=PROJECT
    )

    quality_check = BashOperator(
        task_id="quality_check",
        bash_command=f"{DBT} test --select controle_qualite {DBT_CONFIG}",
        cwd=PROJECT
    )

    extract_transform >> load_data >> run_dbt >> populate_warehouse >> quality_check