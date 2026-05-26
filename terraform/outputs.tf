output "api_gateway_invoke_url" {
  description = "Base URL for API Gateway stage"
  value       = module.api_gateway.invoke_url
}

output "api_gateway_hello_url" {
  description = "GET /hello endpoint URL (public)"
  value       = module.api_gateway.hello_url
}

output "api_gateway_secure_url" {
  description = "GET /secure endpoint URL (requires Cognito ID token)"
  value       = module.api_gateway.secure_url
}

output "cognito_user_pool_id" {
  description = "Cognito user pool ID"
  value       = module.cognito.user_pool_id
}

output "cognito_app_client_id" {
  description = "Cognito app client ID"
  value       = module.cognito.app_client_id
}

output "cognito_test_username" {
  description = "Dev test username"
  value       = module.cognito.test_username
}

output "lambda_function_name" {
  description = "Deployed Lambda function name"
  value       = module.lambda.function_name
}

output "s3_data_bucket" {
  description = "Primary S3 data bucket name"
  value       = module.s3.data_bucket_name
}

output "s3_data_bucket_arn" {
  description = "Primary S3 data bucket ARN"
  value       = module.s3.data_bucket_arn
}

output "s3_prefixes" {
  description = "S3 key prefixes (raw, cleaned, parquet, models)"
  value       = module.s3.prefixes
}

output "alb_dns_name" {
  description = "ALB DNS (debug — target group -> EC2)"
  value       = module.alb_ec2.alb_dns_name
}

output "api_gateway_presign_url" {
  description = "POST presign via API Gateway + Cognito + VPC Link"
  value       = module.api_gateway.presign_url
}

output "step_function_arn" {
  description = "Step Functions state machine ARN"
  value       = module.stepfunctions.state_machine_arn
}

output "step_function_name" {
  description = "Step Functions state machine name"
  value       = module.stepfunctions.state_machine_name
}

output "glue_workflow_name" {
  description = "Glue ETL workflow name"
  value       = module.glue.workflow_name
}

output "glue_database_name" {
  description = "Glue catalog database"
  value       = module.glue.database_name
}

output "sagemaker_training_role_arn" {
  description = "IAM role used by SageMaker training jobs"
  value       = module.sagemaker.training_role_arn
}

output "sagemaker_training_script_uri" {
  description = "S3 URI of training script zip"
  value       = module.sagemaker.training_script_s3_uri
}

output "sagemaker_endpoint_name" {
  description = "SageMaker endpoint name"
  value       = module.sagemaker.endpoint_name
}

output "name_prefix" {
  description = "Resource naming prefix"
  value       = local.name_prefix
}
