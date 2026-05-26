variable "name_prefix" {
  type = string
}

variable "data_bucket" {
  type        = string
  description = "S3 bucket for training data, model output, and script artifact"
}

variable "training_data_uri" {
  type        = string
  description = "S3 URI prefix for training channel (e.g. s3://bucket/cleaned/)"
}

variable "model_output_uri" {
  type        = string
  description = "S3 URI prefix for training job output (e.g. s3://bucket/models/)"
}

variable "artifacts_prefix" {
  type    = string
  default = "artifacts/sagemaker/"
}

variable "enable_endpoint" {
  type        = bool
  description = "Create SageMaker endpoint (costs money while running)"
  default     = false
}

variable "endpoint_instance_type" {
  type        = string
  description = "SageMaker endpoint instance type"
  default     = "ml.t2.medium"
}
