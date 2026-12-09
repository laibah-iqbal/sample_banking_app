from cosmos import DbtDag, ProjectConfig, ProfileConfig, ExecutionConfig

import os
from datetime import datetime

airflow_home = os.environ["AIRFLOW_HOME"]

profile_config = ProfileConfig(
    profile_name="my_snowflake_profile",
    target_name="dev",
    profiles_yml_filepath="/dbt/profiles.yml",
)

dbt_dag = DbtDag(
    project_config=ProjectConfig(
        f"{airflow_home}/dags/dbt",
    ),
    profile_config=profile_config,
    execution_config=ExecutionConfig(
        dbt_executable_path=f"{airflow_home}/.venv/bin/dbt",
    ),
    # normal dag parameters
    schedule_interval="@daily",
    start_date=datetime(2026, 12, 5),
    catchup=False,
    dag_id="dbt_dag",
    default_args={"retries": 2},
)