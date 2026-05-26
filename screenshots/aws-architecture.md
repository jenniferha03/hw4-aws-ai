# Sensor Pipeline — AWS Architecture (Screenshots)

**Project:** `sensor-pipeline` (dev)  
**Region:** `us-east-1`  
**Flow:** API Gateway → Cognito → VPC Link → Spring Boot upload → S3 `raw/` → EventBridge → Step Functions → Glue ETL → SageMaker training → SageMaker endpoint

---

## 1. API Gateway + Lambda

Lambda function integrated with API Gateway (`GET /hello`, public).

![Lambda function overview](01-api-gateway-lambda.png)

API resources and methods.

![API Gateway resources](01-api-gateway-resources.png)

Production stage and invoke URL (API ID redacted).

![API Gateway stage prod](01-api-gateway-stages.png)

Postman test `GET /hello` → 200 OK.

![Postman hello test](01-test-postman.png)

---

## 2. Cognito

User pool overview (pool ID / account redacted).

![Cognito user pool](02-cognito.png)

App client and test user.

![Cognito app clients](02-cognito-app-clients.png)

![Cognito test user](02-cognito-test-user.png)

API Gateway Cognito authorizer on protected routes.

![API Gateway authorizer](02-cognito-api-gateway-authorizers.png)

---

## 3. S3

Data bucket prefixes: `raw/`, `cleaned/`, `parquet/`, `models/`, `artifacts/`, `glue-scripts/`.

![S3 bucket prefixes](03-s3-bucket-prefixes.png)

Bucket security: block public access and encryption.

![S3 permissions](03-s3-security-permissions.png)

![S3 encryption](03-s3-security-encryption.png)

---

## 4. VPC, ALB, EC2, VPC Link, Presign API

VPC subnets and NACL / security groups.

![VPC subnets](04-vpc-subnets.png)

![VPC NACL and SG](04-vpc-nacl-sg.png)

ALB and NLB target groups (healthy).

![ALB target group](04-alb-targets-01.png)

![NLB target group](04-alb-targets-02.png)

EC2 instance running Spring Boot (instance ID redacted).

![EC2 instance](04-ec2-instance.png)

API Gateway VPC Link to private NLB.

![VPC Link](04-api-vpc-link.png)

`POST /api/upload/presign` with Cognito authorizer.

![Presign method](04-api-presign-method.png)

---

## 5. Upload + Step Functions trigger

CSV uploaded to `raw/` via pre-signed URL.

![S3 raw upload](05-s3-upload.png)

EventBridge rule: S3 `raw/` CSV → Step Functions.

![EventBridge rule](06-eventbridge-rule.png)

Step Functions execution (S3 upload trigger).

![Step Functions execution](06-stepfunctions-execution.png)

---

## 6. Glue ETL

Glue Data Catalog database.

![Glue catalog](07-glue-catalog.png)

Glue jobs (clean CSV → parquet).

![Glue jobs](07-glue-jobs.png)

Glue workflow graph (Job1 → Job2).

![Glue workflow](07-glue-workflow.png)

S3 outputs after ETL.

![S3 cleaned output](07-glue-s3-output-cleaned.png)

![S3 parquet output](07-glue-s3-output-parquet.png)

---

## 7. Full pipeline (Step Functions + SageMaker training)

Step Functions executions (includes failed debug runs; latest run **Succeeded**).

![Step Functions executions list](08-stepfunctions-pipeline-succeeded.png)

Successful execution graph: Glue workflow → SageMaker training.

![Step Functions graph](08-stepfunctions-pipeline-succeeded-graph.png)

SageMaker training job **Completed**.

![SageMaker training completed](08-sagemaker-training-completed.png)

Model artifact on S3.

![S3 model artifact](08-s3-model-artifact.png)

---

## 8. SageMaker endpoint + inference

SageMaker model (container + model data).

![SageMaker model](09-sagemaker-model.png)

Endpoint **InService**.

![SageMaker endpoint InService](09-sagemaker-endpoint-inservice.png)

Invoke test: `POST /invocations` → HTTP 200 (CloudWatch).

![Endpoint invoke log](09-sagemaker-endpoint-invoke.png)

---

*Sensitive IDs (AWS account, API ID, Cognito pool ID, instance ID) are redacted in screenshots.*
