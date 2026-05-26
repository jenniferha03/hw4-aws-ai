variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR — allow NLB (VPC Link) to reach EC2"
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "instance_type" {
  type    = string
  default = "t3.micro"
}

variable "s3_bucket_name" {
  type = string
}

variable "s3_bucket_arn" {
  type = string
}

variable "s3_raw_prefix" {
  type    = string
  default = "raw/"
}

variable "spring_boot_dir" {
  type        = string
  description = "Path to spring-boot-upload project root"
}
