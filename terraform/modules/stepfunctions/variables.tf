variable "name_prefix" {
  type = string
}

variable "s3_bucket_name" {
  type = string
}

variable "s3_raw_prefix" {
  type    = string
  default = "raw/"
}

variable "state_machine_definition_path" {
  type        = string
  description = "Path to ASL definition JSON (minimal stub or full Glue + SageMaker pipeline)"
}

variable "enable_full_pipeline" {
  type        = bool
  description = "Use templated full ASL with Glue + SageMaker (requires glue/sagemaker modules)"
  default     = false
}

# Required when enable_full_pipeline = true
variable "glue_workflow_name" {
  type    = string
  default = ""
}

variable "sagemaker_training_role_arn" {
  type    = string
  default = ""
}

variable "training_data_s3_uri" {
  type    = string
  default = ""
}

variable "model_output_s3_uri" {
  type    = string
  default = ""
}

variable "training_script_s3_uri" {
  type    = string
  default = ""
}
