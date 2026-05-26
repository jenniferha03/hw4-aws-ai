output "rest_api_id" {
  description = "REST API ID"
  value       = aws_api_gateway_rest_api.this.id
}

output "stage_name" {
  description = "Deployed stage name"
  value       = aws_api_gateway_stage.prod.stage_name
}

output "invoke_url" {
  description = "Base invoke URL for the deployed stage"
  value       = aws_api_gateway_stage.prod.invoke_url
}

output "hello_url" {
  description = "Public GET /hello"
  value       = "${aws_api_gateway_stage.prod.invoke_url}/hello"
}

output "secure_url" {
  description = "Protected GET /secure (requires Cognito ID token)"
  value       = "${aws_api_gateway_stage.prod.invoke_url}/secure"
}

output "authorizer_id" {
  description = "Cognito authorizer ID"
  value       = aws_api_gateway_authorizer.cognito.id
}

output "presign_url" {
  description = "POST /api/upload/presign (Cognito + VPC Link -> EC2)"
  value       = "${aws_api_gateway_stage.prod.invoke_url}/api/upload/presign"
}

output "vpc_link_id" {
  value = aws_api_gateway_vpc_link.this.id
}
