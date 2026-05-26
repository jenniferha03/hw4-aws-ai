# Sensor Pipeline — AWS Architecture (Screenshots)

**Project:** `sensor-pipeline` (dev)  
**Region:** `us-east-1`  
**Flow:** API Gateway → Cognito → VPC Link → Spring Boot upload → S3 `raw/` → EventBridge → Step Functions → Glue ETL → SageMaker training → SageMaker endpoint

---

## 1. API Gateway + Lambda

Lambda function integrated with API Gateway (`GET /hello`, public).

Lambda function overview

API resources and methods

API Gateway resources

Production stage and invoke URL (API ID redacted)

API Gateway stage prod

Postman test `GET /hello` → 200 OK

Postman hello test

---

## 2. Cognito

User pool overview (pool ID / account redacted)

Cognito user pool

App client and test user

Cognito app clients

Cognito test user

API Gateway Cognito authorizer on protected routes

API Gateway authorizer

---

## 3. S3

Data bucket prefixes: `raw/`, `cleaned/`, `parquet/`, `models/`, `artifacts/`, `glue-scripts/`

S3 bucket prefixes

Bucket security: block public access and encryption

S3 permissions

S3 encryption

---

## 4. VPC, ALB, EC2, VPC Link, Presign API

VPC subnets and NACL / security groups

VPC subnets

VPC NACL and SG

ALB and NLB target groups (healthy)

ALB target group

NLB target group

EC2 instance running Spring Boot (instance ID redacted)

EC2 instance

API Gateway VPC Link to private NLB

VPC Link

`POST /api/upload/presign` with Cognito authorizer

Presign method

---

## 5. Upload + Step Functions trigger

CSV uploaded to `raw/` via pre-signed URL.

S3 raw upload

EventBridge rule: S3 `raw/` CSV → Step Functions

EventBridge rule

Step Functions execution (S3 upload trigger)

Step Functions execution

---

## 6. Glue ETL

Glue Data Catalog database

Glue catalog

Glue jobs (clean CSV → parquet)

Glue jobs

Glue workflow graph (Job1 → Job2)

Glue workflow

S3 outputs after ETL

S3 cleaned output

S3 parquet output

---

## 7. Full pipeline (Step Functions + SageMaker training)

Step Functions executions (includes failed debug runs; latest run **Succeeded**)

Step Functions executions list

Successful execution graph: Glue workflow → SageMaker training

Step Functions graph

SageMaker training job **Completed**

SageMaker training completed

Model artifact on S3

S3 model artifact

---

## 8. SageMaker endpoint + inference

SageMaker model (container + model data)

SageMaker model

Endpoint **InService**

SageMaker endpoint InService

Invoke test: `POST /invocations` → HTTP 200 (CloudWatch)

Endpoint invoke log

---

*Sensitive IDs (AWS account, API ID, Cognito pool ID, instance ID) are redacted in screenshots.*