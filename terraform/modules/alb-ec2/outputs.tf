output "alb_arn" {
  description = "Application Load Balancer ARN"
  value       = aws_lb.app.arn
}

output "alb_dns_name" {
  description = "ALB DNS name (direct test / debugging)"
  value       = aws_lb.app.dns_name
}

output "nlb_arn" {
  description = "Network Load Balancer ARN for API Gateway VPC Link"
  value       = aws_lb.nlb.arn
}

output "ec2_instance_id" {
  value = aws_instance.app.id
}

output "vpc_link_target_arn" {
  description = "Target ARN for aws_api_gateway_vpc_link"
  value       = aws_lb.nlb.arn
}

output "backend_base_url" {
  description = "Base URL for HTTP integrations via VPC Link (NLB listener)"
  value       = "http://${aws_lb.nlb.dns_name}:8080"
}
