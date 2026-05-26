variable "name_prefix" {
  type = string
}

variable "data_bucket" {
  type        = string
  description = "S3 bucket for raw, cleaned, parquet, and glue scripts"
}

variable "raw_bucket" {
  type        = string
  description = "Same as data_bucket (kept for module compatibility)"
}

variable "cleaned_bucket" {
  type = string
}

variable "parquet_bucket" {
  type = string
}

variable "raw_prefix" {
  type    = string
  default = "raw/"
}
