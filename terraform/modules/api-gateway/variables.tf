variable "name_prefix" {
  type = string
}

variable "lambda_invoke_arn" {
  type        = string
  description = "Lambda invoke ARN from the lambda module"
}

variable "lambda_function_name" {
  type        = string
  description = "Lambda function name for invoke permission"
}

variable "cognito_user_pool_arn" {
  type        = string
  description = "Cognito user pool ARN for the API authorizer"
}

variable "stage_name" {
  type        = string
  description = "API Gateway stage name"
  default     = "prod"
}

variable "vpc_link_target_arn" {
  type        = string
  description = "NLB ARN for VPC Link"
}

variable "backend_base_url" {
  type        = string
  description = "Spring Boot base URL reachable via VPC Link (e.g. http://nlb-dns:8080)"
}
