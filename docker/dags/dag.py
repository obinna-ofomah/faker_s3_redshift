from faker_s3_pipeline  import faker_to_s3
from airflow import DAG
from datetime import datetime
from airflow.operators.python import PythonOperator
from airflow.providers.amazon.aws.transfers.s3_to_redshift import (S3ToRedshiftOperator)

loaded_file = f"{datetime.now().date().strftime("%Y-%m-%d")}_fake_data.parquet"

default_args = {
    'owner': 'Obinna Ofomah',
    'start_date': datetime(2025, 8, 10, 0),
    'schedule_interval': '@daily',
    'retries': 3
}

dag = DAG(
    dag_id='faker_etl_pipeline',
    default_args=default_args
)

write_to_s3 = PythonOperator(
    task_id='load_to_s3',
    python_callable=faker_to_s3,
    dag=dag
)

copy_to_redshift = S3ToRedshiftOperator(
    task_id='load_to_redshift',
    schema='public',
    table='sales',
    s3_bucket="faker-demo-store",
    s3_key=loaded_file,
    redshift_conn_id='redshift',
    aws_conn_id='aws',
    copy_options=["FORMAT AS PARQUET"],
    method="APPEND",
    dag=dag
)

write_to_s3 >> copy_to_redshift
