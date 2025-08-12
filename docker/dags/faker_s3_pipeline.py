import datetime
import random

import awswrangler as wr
import boto3
import pandas as pd
from airflow.models import Variable
from faker import Faker

fake = Faker()


def faker_to_s3():
    """
    A pipeline that generates fake data and write same to Amazon S3
    Args:
        n (int): The number of records/rows to generate
    """
    records = []
    for _ in range(random.randint(500_000, 1_000_000)):
        info = {"order_date" : fake.date_time(),
                "customer_name": fake.name(),
                "address": fake.address(),
                "quantity_purchased": random.randint(10, 200),
                "price": random.randint(5000, 100_000)
                }
        records.append(info)

    df = pd.DataFrame(records)
    # df['quantity_purchased'] =  df['quantity_purchased'].astype('int32')
    # df['price'] = df['price'].astype('int32')
    today = datetime.datetime.now().date()
    ingestion_date = today.strftime("%Y-%m-%d")

    session = boto3.Session(aws_access_key_id=Variable.get('access_key'),
                            aws_secret_access_key=Variable.get('secret_key'),
                            region_name=Variable.get('region')
                            )

    file_name = f"{ingestion_date}_fake_data.parquet"
    bucket = "faker-demo-store"
    path = f"s3://{bucket}/{file_name}"

    wr.s3.to_parquet(
        df=df,
        path=path,
        dataset=True,
        mode='append',
        boto3_session=session
    )



