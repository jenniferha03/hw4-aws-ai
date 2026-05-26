data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

locals {
  state_machine_definition = templatefile(var.state_machine_definition_path, {
    glue_workflow_name          = var.glue_workflow_name
    sagemaker_training_role_arn = var.sagemaker_training_role_arn
    training_data_s3_uri        = var.training_data_s3_uri
    model_output_s3_uri         = var.model_output_s3_uri
    training_script_s3_uri      = var.training_script_s3_uri
  })
}

# --- Step Functions ---
data "aws_iam_policy_document" "sfn_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["states.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "sfn_execution" {
  count = var.enable_full_pipeline ? 1 : 0

  statement {
    sid = "GlueWorkflow"
    actions = [
      "glue:StartWorkflowRun",
      "glue:GetWorkflowRun",
      "glue:GetWorkflow",
    ]
    resources = ["*"]
  }

  statement {
    sid = "SageMakerTraining"
    actions = [
      "sagemaker:CreateTrainingJob",
      "sagemaker:DescribeTrainingJob",
      "sagemaker:ListTrainingJobs",
    ]
    resources = ["*"]
  }

  statement {
    sid = "PassTrainingRole"
    actions = ["iam:PassRole"]
    resources = [var.sagemaker_training_role_arn]
    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values   = ["sagemaker.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "sfn" {
  name               = "${var.name_prefix}-sfn-role"
  assume_role_policy = data.aws_iam_policy_document.sfn_assume.json
}

resource "aws_iam_role_policy" "sfn" {
  count  = var.enable_full_pipeline ? 1 : 0
  name   = "${var.name_prefix}-sfn-policy"
  role   = aws_iam_role.sfn.id
  policy = data.aws_iam_policy_document.sfn_execution[0].json
}

resource "aws_sfn_state_machine" "pipeline" {
  name     = "${var.name_prefix}-pipeline"
  role_arn = aws_iam_role.sfn.arn

  definition = var.enable_full_pipeline ? local.state_machine_definition : file(var.state_machine_definition_path)
}

# --- S3 → EventBridge → Step Functions ---
resource "aws_s3_bucket_notification" "eventbridge" {
  bucket      = var.s3_bucket_name
  eventbridge = true
}

data "aws_iam_policy_document" "eventbridge_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "eventbridge_sfn" {
  statement {
    actions   = ["states:StartExecution"]
    resources = [aws_sfn_state_machine.pipeline.arn]
  }
}

resource "aws_iam_role" "eventbridge_sfn" {
  name               = "${var.name_prefix}-events-sfn-role"
  assume_role_policy = data.aws_iam_policy_document.eventbridge_assume.json
}

resource "aws_iam_role_policy" "eventbridge_sfn" {
  name   = "${var.name_prefix}-events-sfn-policy"
  role   = aws_iam_role.eventbridge_sfn.id
  policy = data.aws_iam_policy_document.eventbridge_sfn.json
}

resource "aws_cloudwatch_event_rule" "s3_raw_csv_upload" {
  name        = "${var.name_prefix}-s3-raw-csv"
  description = "Trigger pipeline when a CSV is uploaded under raw/"

  event_pattern = jsonencode({
    source      = ["aws.s3"]
    detail-type = ["Object Created"]
    detail = {
      bucket = {
        name = [var.s3_bucket_name]
      }
      object = {
        key = [{
          prefix = var.s3_raw_prefix
        }]
      }
    }
  })
}

resource "aws_cloudwatch_event_target" "start_pipeline" {
  rule      = aws_cloudwatch_event_rule.s3_raw_csv_upload.name
  target_id = "StartPipeline"
  arn       = aws_sfn_state_machine.pipeline.arn
  role_arn  = aws_iam_role.eventbridge_sfn.arn

  input_transformer {
    input_paths = {
      bucket = "$.detail.bucket.name"
      key    = "$.detail.object.key"
    }
    input_template = <<-EOF
      {"bucket":<bucket>,"key":<key>}
    EOF
  }
}
