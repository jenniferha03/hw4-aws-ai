output "training_role_arn" {
  description = "IAM role for SageMaker training jobs"
  value       = aws_iam_role.training.arn
}

output "training_data_uri" {
  description = "S3 URI for training input channel"
  value       = var.training_data_uri
}

output "model_output_uri" {
  description = "S3 URI for training job artifacts"
  value       = var.model_output_uri
}

output "training_script_s3_uri" {
  description = "S3 URI of zipped train.py for sagemaker_submit_directory"
  value       = "s3://${var.data_bucket}/${aws_s3_object.train_script.key}"
}

output "latest_training_job_name" {
  description = "Latest completed training job name (local lookup)"
  value       = try(data.external.latest_model_artifact.result.training_job_name, "")
}

output "latest_model_data_url" {
  description = "Latest completed model artifact S3 URL (local lookup)"
  value       = try(data.external.latest_model_artifact.result.model_data_url, "")
}

output "endpoint_name" {
  description = "SageMaker endpoint name (when enabled)"
  value       = try(aws_sagemaker_endpoint.this[0].name, "")
}
