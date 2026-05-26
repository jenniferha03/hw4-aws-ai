"""
Glue Job 2: Read cleaned CSV → convert to Parquet → s3 parquet/
"""
import sys

from awsglue.context import GlueContext
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext

from workflow_utils import resolve_input_key

args = getResolvedOptions(
    sys.argv,
    ["JOB_NAME", "cleaned_bucket", "parquet_bucket"],
)

sc = SparkContext()
glue_context = GlueContext(sc)
spark = glue_context.spark_session

input_key = resolve_input_key(sys.argv)
basename = input_key.split("/")[-1]
cleaned_key = basename.replace(".csv", "_cleaned.csv")
cleaned_path = f"s3://{args['cleaned_bucket']}/cleaned/{cleaned_key}"
parquet_base = f"s3://{args['parquet_bucket']}/parquet/"
parquet_name = basename.replace(".csv", "")
parquet_path = f"{parquet_base}{parquet_name}/"

df = spark.read.option("header", True).csv(cleaned_path)
df.write.mode("overwrite").parquet(parquet_path)

print(f"PARQUET_OUTPUT_PATH={parquet_path}")
