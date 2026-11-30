output "website_url" {
  description = "Open this URL in your browser (public ALB)"
  value       = "http://${aws_lb.web.dns_name}"
}

output "app_tier_url" {
  description = "App tier reached through the web tier"
  value       = "http://${aws_lb.web.dns_name}/app/"
}

output "internal_app_alb_dns" {
  description = "Internal ALB of the app tier (only reachable inside the VPC)"
  value       = aws_lb.app.dns_name
}

output "rds_endpoint" {
  description = "RDS MySQL endpoint"
  value       = aws_db_instance.main.address
}

output "rds_secret_arn" {
  description = "Secrets Manager secret holding the DB master password"
  value       = aws_db_instance.main.master_user_secret[0].secret_arn
}

output "website_bucket" {
  description = "Private S3 bucket holding the website files"
  value       = aws_s3_bucket.site.id
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "nat_gateway_public_ips" {
  value = aws_eip.nat[*].public_ip
}
