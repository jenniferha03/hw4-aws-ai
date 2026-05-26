data "aws_region" "current" {}

locals {
  train_script_path     = "${path.module}/../../../sagemaker/train/train.py"
  inference_script_path = "${path.module}/../../../sagemaker/inference/inference.py"

  train_script_s3_key     = "${var.artifacts_prefix}train_source.tar.gz"
  inference_script_s3_key = "${var.artifacts_prefix}inference_source.tar.gz"
}

data "archive_file" "train_script" {
  type        = "tar.gz"
  source_file = local.train_script_path
  output_path = "${path.module}/.train_source.tar.gz"
}

resource "aws_s3_object" "train_script" {
  bucket = var.data_bucket
  key    = local.train_script_s3_key
  source = data.archive_file.train_script.output_path
  etag   = filemd5(data.archive_file.train_script.output_path)
}

data "archive_file" "inference_script" {
  type        = "tar.gz"
  source_file = local.inference_script_path
  output_path = "${path.module}/.inference_source.tar.gz"
}

resource "aws_s3_object" "inference_script" {
  bucket = var.data_bucket
  key    = local.inference_script_s3_key
  source = data.archive_file.inference_script.output_path
  etag   = filemd5(data.archive_file.inference_script.output_path)
}

resource "aws_iam_role" "training" {
  name = "${var.name_prefix}-sagemaker-training"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "sagemaker.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

data "aws_iam_policy_document" "training_s3" {
  statement {
    sid = "S3DataAndModels"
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

resource "aws_iam_role_policy" "training_s3" {
  name   = "${var.name_prefix}-sagemaker-s3"
  role   = aws_iam_role.training.id
  policy = data.aws_iam_policy_document.training_s3.json
}

resource "aws_iam_role_policy_attachment" "training_sagemaker" {
  role       = aws_iam_role.training.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
}

# --- SageMaker real-time endpoint ---

data "external" "latest_model_artifact" {
  program = [
    "bash",
    "-lc",
    <<-EOT
set -euo pipefail
JOB=$(aws sagemaker list-training-jobs --sort-by CreationTime --sort-order Descending --max-results 20 --query 'TrainingJobSummaries[?TrainingJobStatus==`Completed`].TrainingJobName | [0]' --output text)
URI=$(aws sagemaker describe-training-job --training-job-name "$JOB" --query 'ModelArtifacts.S3ModelArtifacts' --output text)
printf '{"training_job_name":"%s","model_data_url":"%s"}' "$JOB" "$URI"
EOT
  ]
}

locals {
  sklearn_image_uri        = "683313688378.dkr.ecr.${data.aws_region.current.name}.amazonaws.com/sagemaker-scikit-learn:1.2-1-cpu-py3"
  model_data_url           = data.external.latest_model_artifact.result.model_data_url
  latest_training_job_name = data.external.latest_model_artifact.result.training_job_name
  inference_code_s3_uri    = "s3://${var.data_bucket}/${aws_s3_object.inference_script.key}"
}

resource "aws_sagemaker_model" "this" {
  count              = var.enable_endpoint ? 1 : 0
  name               = "${var.name_prefix}-model"
  execution_role_arn = aws_iam_role.training.arn

  primary_container {
    image          = local.sklearn_image_uri
    model_data_url = local.model_data_url
    environment = {
      SAGEMAKER_PROGRAM          = "inference.py"
      SAGEMAKER_SUBMIT_DIRECTORY = local.inference_code_s3_uri
      SAGEMAKER_REGION           = data.aws_region.current.name
      INFERENCE_CODE_ETAG        = aws_s3_object.inference_script.etag
    }
  }

  depends_on = [aws_s3_object.inference_script]
}

resource "aws_sagemaker_endpoint_configuration" "this" {
  count = var.enable_endpoint ? 1 : 0
  name  = "${var.name_prefix}-endpoint-config"

  production_variants {
    variant_name           = "AllTraffic"
    model_name             = aws_sagemaker_model.this[0].name
    initial_instance_count = 1
    instance_type          = var.endpoint_instance_type
  }
}

resource "aws_sagemaker_endpoint" "this" {
  count                 = var.enable_endpoint ? 1 : 0
  name                  = "${var.name_prefix}-endpoint"
  endpoint_config_name  = aws_sagemaker_endpoint_configuration.this[0].name
}
