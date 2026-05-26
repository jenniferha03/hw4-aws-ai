output "user_pool_id" {
  description = "Cognito user pool ID"
  value       = aws_cognito_user_pool.this.id
}

output "user_pool_arn" {
  description = "Cognito user pool ARN (for API Gateway authorizer)"
  value       = aws_cognito_user_pool.this.arn
}

output "app_client_id" {
  description = "Cognito app client ID (no secret — public client)"
  value       = aws_cognito_user_pool_client.api.id
}

output "issuer_url" {
  description = "JWT issuer URL for this user pool"
  value       = "https://cognito-idp.${data.aws_region.current.name}.amazonaws.com/${aws_cognito_user_pool.this.id}"
}

output "test_username" {
  description = "Dev test login (email — pool uses email as username)"
  value       = var.create_test_user ? var.test_user_email : null
}

data "aws_region" "current" {}
