output "workflow_name" {
  value = aws_glue_workflow.this.name
}

output "database_name" {
  value = aws_glue_catalog_database.this.name
}

output "clean_job_name" {
  value = aws_glue_job.clean_csv.name
}

output "parquet_job_name" {
  value = aws_glue_job.csv_to_parquet.name
}

output "crawler_name" {
  value = aws_glue_crawler.raw.name
}
