# Root module — wire child modules

locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

# --- API Gateway + Lambda ---
module "lambda" {
  source      = "./modules/lambda"
  name_prefix = local.name_prefix
}

module "cognito" {
  source               = "./modules/cognito"
  name_prefix          = local.name_prefix
  callback_urls        = var.cognito_callback_urls
  logout_urls          = var.cognito_logout_urls
  create_test_user     = var.cognito_create_test_user
  test_user_email      = var.cognito_test_user_email
  test_user_password   = var.cognito_test_user_password
}

# --- S3 (before EC2 — JAR artifact bucket) ---
module "s3" {
  source        = "./modules/s3"
  name_prefix   = local.name_prefix
  force_destroy = var.s3_force_destroy
}

module "vpc" {
  source      = "./modules/vpc"
  name_prefix = local.name_prefix
}

module "alb_ec2" {
  source             = "./modules/alb-ec2"
  name_prefix        = local.name_prefix
  vpc_id             = module.vpc.vpc_id
  vpc_cidr           = module.vpc.vpc_cidr
  public_subnet_ids  = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  instance_type      = var.ec2_instance_type
  s3_bucket_name     = module.s3.data_bucket_name
  s3_bucket_arn      = module.s3.data_bucket_arn
  s3_raw_prefix      = module.s3.prefixes.raw
  spring_boot_dir    = "${path.module}/../spring-boot-upload"
}

module "api_gateway" {
  source                = "./modules/api-gateway"
  name_prefix           = local.name_prefix
  lambda_invoke_arn     = module.lambda.invoke_arn
  lambda_function_name  = module.lambda.function_name
  cognito_user_pool_arn = module.cognito.user_pool_arn
  vpc_link_target_arn   = module.alb_ec2.vpc_link_target_arn
  backend_base_url      = module.alb_ec2.backend_base_url
}

# --- Glue ---
module "glue" {
  source         = "./modules/glue"
  name_prefix    = local.name_prefix
  data_bucket    = module.s3.data_bucket_name
  raw_bucket     = module.s3.raw_bucket_name
  cleaned_bucket = module.s3.cleaned_bucket_name
  parquet_bucket = module.s3.parquet_bucket_name
  raw_prefix     = module.s3.prefixes.raw
}

module "sagemaker" {
  source      = "./modules/sagemaker"
  name_prefix = local.name_prefix
  data_bucket = module.s3.data_bucket_name
  training_data_uri = "s3://${module.s3.data_bucket_name}/${module.s3.prefixes.cleaned}"
  model_output_uri  = "s3://${module.s3.data_bucket_name}/${module.s3.prefixes.models}"
  enable_endpoint   = true
}

module "stepfunctions" {
  source                        = "./modules/stepfunctions"
  name_prefix                     = local.name_prefix
  s3_bucket_name                  = module.s3.data_bucket_name
  s3_raw_prefix                   = module.s3.prefixes.raw
  state_machine_definition_path = "${path.module}/../stepfunctions/state_machine.asl.json"
  enable_full_pipeline            = true
  glue_workflow_name              = module.glue.workflow_name
  sagemaker_training_role_arn     = module.sagemaker.training_role_arn
  training_data_s3_uri            = module.sagemaker.training_data_uri
  model_output_s3_uri             = module.sagemaker.model_output_uri
  training_script_s3_uri          = module.sagemaker.training_script_s3_uri
}
