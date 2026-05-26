"""
Glue Job 1: Load CSV from S3 raw/ → clean → write to cleaned/
"""
import sys

from awsglue.context import GlueContext
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext

from workflow_utils import put_run_property, resolve_input_key

args = getResolvedOptions(
    sys.argv,
    ["JOB_NAME", "raw_bucket", "raw_prefix", "cleaned_bucket"],
)

sc = SparkContext()
glue_context = GlueContext(sc)
spark = glue_context.spark_session

input_key = resolve_input_key(sys.argv)

if input_key.startswith("raw/"):
    raw_path = f"s3://{args['raw_bucket']}/{input_key}"
else:
    raw_prefix = args.get("raw_prefix", "raw/")
    raw_path = f"s3://{args['raw_bucket']}/{raw_prefix}{input_key}"

basename = input_key.split("/")[-1]
cleaned_key = basename.replace(".csv", "_cleaned.csv")
cleaned_path = f"s3://{args['cleaned_bucket']}/cleaned/{cleaned_key}"

df = spark.read.option("header", True).option("inferSchema", True).csv(raw_path)
df = df.dropna(how="all").dropDuplicates()

if "sensor_value" in df.columns:
    from pyspark.sql.functions import col

    df = df.withColumn("sensor_value", col("sensor_value").cast("double"))

df.coalesce(1).write.mode("overwrite").option("header", True).csv(cleaned_path)

put_run_property(sys.argv, "input_key", input_key)
put_run_property(sys.argv, "cleaned_key", cleaned_key)

print(f"CLEANED_OUTPUT_KEY={cleaned_key}")
