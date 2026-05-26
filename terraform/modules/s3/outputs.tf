output "data_bucket_name" {
  description = "Primary data bucket name"
  value       = aws_s3_bucket.data.id
}

output "data_bucket_arn" {
  description = "Primary data bucket ARN (for EC2 IAM, Glue, etc.)"
  value       = aws_s3_bucket.data.arn
}

output "raw_bucket_name" {
  description = "Bucket for raw uploads (prefix raw/)"
  value       = aws_s3_bucket.data.id
}

output "cleaned_bucket_name" {
  description = "Bucket for cleaned CSV (prefix cleaned/)"
  value       = aws_s3_bucket.data.id
}

output "parquet_bucket_name" {
  description = "Bucket for parquet output (prefix parquet/)"
  value       = aws_s3_bucket.data.id
}

output "models_bucket_name" {
  description = "Bucket for SageMaker model artifacts (prefix models/)"
  value       = aws_s3_bucket.data.id
}

output "prefixes" {
  description = "S3 key prefixes inside the data bucket"
  value = {
    raw      = "raw/"
    cleaned  = "cleaned/"
    parquet  = "parquet/"
    models   = "models/"
  }
}
