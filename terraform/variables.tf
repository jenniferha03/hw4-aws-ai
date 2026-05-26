variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "environment" {
  description = "Environment name prefix for resources"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Short name used in resource naming"
  type        = string
  default     = "sensor-pipeline"
}

variable "cognito_callback_urls" {
  description = "Allowed callback URLs for Cognito app client"
  type        = list(string)
  default     = ["http://localhost:3000/callback"]
}

variable "cognito_logout_urls" {
  description = "Allowed logout URLs for Cognito app client"
  type        = list(string)
  default     = ["http://localhost:3000/"]
}

variable "cognito_create_test_user" {
  description = "Create a dev test user in Cognito"
  type        = bool
  default     = true
}

variable "cognito_test_user_email" {
  description = "Dev test user email"
  type        = string
  default     = "testuser@example.com"
}

variable "cognito_test_user_password" {
  description = "Dev test user password (min 8 chars, upper, lower, number)"
  type        = string
  sensitive   = true
  default     = "TestPass123!"
}

variable "ec2_instance_type" {
  description = "EC2 instance type for Spring Boot"
  type        = string
  default     = "t3.micro"
}

variable "s3_force_destroy" {
  description = "Allow Terraform to empty and delete S3 buckets on destroy (dev only)"
  type        = bool
  default     = true
}
