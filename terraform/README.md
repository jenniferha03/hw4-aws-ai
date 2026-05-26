# Terraform — apply order

1. `module.s3` — buckets for raw / cleaned / parquet / models
2. `module.vpc` — VPC, subnets, NACL, NAT
3. `module.cognito` — user pool + app client
4. `module.lambda` + `module.api_gateway` — public routes
5. `module.alb_ec2` — ALB, target group, EC2, security groups
6. Extend `module.api_gateway` — VPC Link to ALB
7. `module.glue` — catalog, jobs, workflow
8. `module.stepfunctions` + `module.sagemaker` — orchestration + training + endpoint

Each service lives under `modules/<name>/` with its own `main.tf`, `variables.tf`, `outputs.tf`.
