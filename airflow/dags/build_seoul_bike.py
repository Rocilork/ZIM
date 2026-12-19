"""DAG ЛР № 8: собрать подготовленный слой, витрину и метрики средствами dbt.

Запуск начинается только после успешной загрузки исходного снимка в raw за ту же
логическую дату. Логическая дата одновременно служит датой партиции raw и
параметром `source_ingested_on` для dbt.
"""

import os
from datetime import datetime
from pathlib import Path

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.sensors.external_task import ExternalTaskSensor

# Каталог проекта внутри образа. Переменная задана в docker-compose.yml, поэтому
# в стенде значение не меняется; она же позволяет запускать даг вне контейнера.
PROJECT_ROOT = Path(os.environ.get("PROJECT_ROOT", "/opt/airflow/project"))
DBT_DIR = (PROJECT_ROOT / "dbt").as_posix()

# Логическая дата должна совпадать с ingest_raw: ЛР № 3 и ЛР № 4 читают
# партицию s3://raw/seoul_bike/ingested_on=2026-11-12/SeoulBikeData.csv.
PARTITION_DATE = datetime(2026, 11, 12)

DBT_COMMAND = (
    f"dbt build "
    f"--project-dir {DBT_DIR} "
    f"--profiles-dir {DBT_DIR} "
    "--vars '{"
    '"source_ingested_on": "{{ ds }}", '
    '"dataset_slug": "seoul_bike"'
    "}'"
)

with DAG(
    dag_id="build_seoul_bike",
    description="Обновляет подготовленный слой, карантин, витрину и метрики средствами dbt.",
    start_date=PARTITION_DATE,
    end_date=PARTITION_DATE,
    schedule="@daily",
    catchup=True,
    tags=["dbt", "seoul-bike"],
    max_active_runs=1,
) as dag:
    wait_for_raw = ExternalTaskSensor(
        task_id="wait_for_raw",
        external_dag_id="ingest_raw",
        external_task_id="load_to_raw",
        failed_states=["failed"],
        mode="reschedule",
        poke_interval=5,
        timeout=600,
    )

    dbt_build = BashOperator(
        task_id="dbt_build",
        bash_command=DBT_COMMAND,
        cwd=str(PROJECT_ROOT),
        append_env=True,
    )

    wait_for_raw >> dbt_build
