data "aws_region" "current" {}

locals {
  scripts_prefix  = "glue-scripts/"
  job1_script     = "${path.module}/../../../glue-scripts/job1_clean_csv.py"
  job2_script       = "${path.module}/../../../glue-scripts/job2_csv_to_parquet.py"
  workflow_utils    = "${path.module}/../../../glue-scripts/workflow_utils.py"
  extra_py_files    = "s3://${var.data_bucket}/${local.scripts_prefix}workflow_utils.py"
}

# --- Upload Glue scripts to S3 ---
resource "aws_s3_object" "job1_script" {
  bucket = var.data_bucket
  key    = "${local.scripts_prefix}job1_clean_csv.py"
  source = local.job1_script
  etag   = filemd5(local.job1_script)
}

resource "aws_s3_object" "job2_script" {
  bucket = var.data_bucket
  key    = "${local.scripts_prefix}job2_csv_to_parquet.py"
  source = local.job2_script
  etag   = filemd5(local.job2_script)
}

resource "aws_s3_object" "workflow_utils" {
  bucket = var.data_bucket
  key    = "${local.scripts_prefix}workflow_utils.py"
  source = local.workflow_utils
  etag   = filemd5(local.workflow_utils)
}

# --- IAM ---
resource "aws_iam_role" "glue" {
  name = "${var.name_prefix}-glue-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "glue.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

data "aws_iam_policy_document" "glue_s3" {
  statement {
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket",
    ]
    resources = [
      "arn:aws:s3:::${var.data_bucket}",
      "arn:aws:s3:::${var.data_bucket}/*",
    ]
  }
}

resource "aws_iam_role_policy" "glue_s3" {
  name   = "${var.name_prefix}-glue-s3"
  role   = aws_iam_role.glue.id
  policy = data.aws_iam_policy_document.glue_s3.json
}

# --- Glue Data Catalog ---
resource "aws_glue_catalog_database" "this" {
  name        = replace("${var.name_prefix}_sensor_db", "-", "_")
  description = "Sensor pipeline raw and processed data"
}

resource "aws_glue_crawler" "raw" {
  name          = "${var.name_prefix}-raw-crawler"
  role          = aws_iam_role.glue.arn
  database_name = aws_glue_catalog_database.this.name

  s3_target {
    path = "s3://${var.data_bucket}/${var.raw_prefix}"
  }

  schema_change_policy {
    delete_behavior = "LOG"
    update_behavior = "UPDATE_IN_DATABASE"
  }
}

# --- Glue Jobs ---
resource "aws_glue_job" "clean_csv" {
  name         = "${var.name_prefix}-clean-csv"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "4.0"

  command {
    name            = "glueetl"
    script_location = "s3://${var.data_bucket}/${aws_s3_object.job1_script.key}"
    python_version  = "3"
  }

  default_arguments = {
    "--job-language"   = "python"
    "--enable-metrics" = "true"
    "--extra-py-files" = local.extra_py_files
    "--raw_bucket"     = var.data_bucket
    "--raw_prefix"     = var.raw_prefix
    "--cleaned_bucket" = var.data_bucket
  }

  number_of_workers = 2
  worker_type       = "G.1X"
  timeout           = 30

  depends_on = [aws_s3_object.job1_script, aws_s3_object.workflow_utils]
}

resource "aws_glue_job" "csv_to_parquet" {
  name         = "${var.name_prefix}-csv-to-parquet"
  role_arn     = aws_iam_role.glue.arn
  glue_version = "4.0"

  command {
    name            = "glueetl"
    script_location = "s3://${var.data_bucket}/${aws_s3_object.job2_script.key}"
    python_version  = "3"
  }

  default_arguments = {
    "--job-language"   = "python"
    "--enable-metrics" = "true"
    "--extra-py-files" = local.extra_py_files
    "--cleaned_bucket" = var.data_bucket
    "--parquet_bucket" = var.data_bucket
  }

  number_of_workers = 2
  worker_type       = "G.1X"
  timeout           = 30

  depends_on = [aws_s3_object.job2_script, aws_s3_object.workflow_utils]
}

# --- Glue Workflow: Job1 → Job2 ---
resource "aws_glue_workflow" "this" {
  name        = "${var.name_prefix}-etl-workflow"
  description = "Clean CSV then convert to Parquet"
}

resource "aws_glue_trigger" "workflow_start" {
  name          = "${var.name_prefix}-wf-start-clean"
  workflow_name = aws_glue_workflow.this.name
  type          = "ON_DEMAND"

  actions {
    job_name = aws_glue_job.clean_csv.name
  }
}

resource "aws_glue_trigger" "job2_after_job1" {
  name          = "${var.name_prefix}-wf-job2-parquet"
  workflow_name = aws_glue_workflow.this.name
  type          = "CONDITIONAL"

  predicate {
    conditions {
      job_name = aws_glue_job.clean_csv.name
      state    = "SUCCEEDED"
    }
  }

  actions {
    job_name = aws_glue_job.csv_to_parquet.name
  }

  depends_on = [aws_glue_trigger.workflow_start]
}
