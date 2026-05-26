#!/usr/bin/env bash
# Fetch Cognito ID token for API Gateway (Authorization: Bearer <token>)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TF_DIR="${ROOT}/terraform"
REGION="${AWS_REGION:-us-east-1}"

POOL_ID="$(terraform -chdir="${TF_DIR}" output -raw cognito_user_pool_id 2>/dev/null || true)"
CLIENT_ID="$(terraform -chdir="${TF_DIR}" output -raw cognito_app_client_id)"
USERNAME="$(terraform -chdir="${TF_DIR}" output -raw cognito_test_username)"
PASSWORD="${COGNITO_PASSWORD:-TestPass123!}"

RESPONSE="$(aws cognito-idp initiate-auth \
  --region "${REGION}" \
  --auth-flow USER_PASSWORD_AUTH \
  --client-id "${CLIENT_ID}" \
  --auth-parameters "USERNAME=${USERNAME},PASSWORD=${PASSWORD}")"

# API Gateway Cognito authorizer expects the raw ID token (no "Bearer " prefix).
echo "${RESPONSE}" | python3 -c "import sys,json; print(json.load(sys.stdin)['AuthenticationResult']['IdToken'])"
