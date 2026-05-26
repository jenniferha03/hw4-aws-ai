# Homework 4 - Sensor Data Pipeline (AWS)

End-to-end pipeline: API Gateway, Lambda, Cognito, VPC/ALB/EC2 (Spring Boot pre-signed S3 upload), Glue ETL, Step Functions, and SageMaker training + inference endpoint.

## Architecture

```mermaid
flowchart TB
  User[User / Script]
  Cognito[AWS Cognito]
  APIGW[API Gateway]
  Lambda[Lambda]
  VPCLink[VPC Link]
  NLB[NLB]
  ALB[ALB]
  EC2[EC2 - Spring Boot]
  S3Raw[(S3 raw/)]
  EB[EventBridge]
  SF[Step Functions]
  GlueW[Glue Workflow]
  J1[Job1: clean CSV]
  J2[Job2: Parquet]
  S3Clean[(S3 cleaned/)]
  S3Parq[(S3 parquet/)]
  SMTrain[SageMaker Training]
  S3Model[(S3 models/)]
  SMEndpoint[SageMaker Endpoint]

  User --> Cognito
  User --> APIGW
  APIGW --> Lambda
  APIGW --> VPCLink --> NLB --> EC2
  ALB --> EC2
  EC2 -->|pre-signed PUT| S3Raw
  S3Raw --> EB --> SF
  SF --> GlueW --> J1 --> S3Clean --> J2 --> S3Parq
  SF --> SMTrain --> S3Model --> SMEndpoint
```

**Data flow:** Upload CSV via Cognito-protected presign API → S3 `raw/` → EventBridge → Step Functions → Glue (clean → parquet) → SageMaker training → model on S3 → real-time endpoint inference.

## Project structure

```
├── terraform/           # IaC (modules per AWS service)
├── spring-boot-upload/  # EC2 file upload API (pre-signed URLs)
├── glue-scripts/        # Glue Job 1 (clean) + Job 2 (parquet)
├── stepfunctions/       # State machine ASL
├── sagemaker/           # Training + inference scripts
├── data/                # Sample sensor CSV
├── scripts/             # Upload CSV via pre-signed URL
├── homework4.pdf        # AWS console screenshots (submission)
└── screenshots/         # Console PNGs + aws-architecture.md
```

## Prerequisites

- AWS CLI configured (`aws configure`)
- Terraform >= 1.5
- Java 17+ / Maven (Spring Boot)
- Python 3.10+ (Glue scripts, upload script)

## Quick start

```bash
# 1. Copy and edit variables
cp terraform/terraform.tfvars.example terraform/terraform.tfvars

# 2. Deploy infrastructure (order matters — see terraform/README.md)
cd terraform
terraform init
terraform plan
terraform apply

# 3. Build Spring Boot (deploy JAR to EC2 after apply)
cd ../spring-boot-upload
mvn package

# 4. Test Cognito-protected API
TOKEN=$(../scripts/get_cognito_token.sh)
curl -H "Authorization: $TOKEN" "$(terraform output -raw api_gateway_secure_url)"

# 5. Upload sample CSV via API Gateway presign
TOKEN=$(../scripts/get_cognito_token.sh)
python ../scripts/upload_via_presign.py \
  --api-base "$(terraform -chdir=terraform output -raw api_gateway_invoke_url)" \
  --token "$TOKEN" \
  --file ../data/sensor_raw.csv
```

## Components

- API Gateway + Lambda (`GET /hello`, `GET /secure`)
- Cognito authorizer + `POST /api/upload/presign` via VPC Link
- VPC, ALB/NLB, EC2 (Spring Boot pre-signed S3 upload)
- S3 `raw/` upload → EventBridge → Step Functions
- Glue workflow (clean CSV → parquet)
- Step Functions → Glue → SageMaker training → model in S3
- SageMaker real-time endpoint (`POST /invocations`)

## Documentation


| Artifact                                                           | Description                                                              |
| ------------------------------------------------------------------ | ------------------------------------------------------------------------ |
| [homework4.pdf](homework4.pdf)                                     | Console screenshots per AWS service (submit with repo)                   |
| [screenshots/aws-architecture.md](screenshots/aws-architecture.md) | Same content as Markdown + embedded images (edit/regenerate PDF locally) |


