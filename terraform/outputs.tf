output "alb_dns_url" {
  description = "Public HTTP URL of the AWS Application Load Balancer"
  value       = "http://${aws_lb.ecommerce_alb.dns_name}"
}

output "vpc_id" {
  description = "Provisioned AWS VPC ID"
  value       = aws_vpc.main.id
}

output "s3_bucket_name" {
  description = "Encrypted S3 bucket for product media and backups"
  value       = aws_s3_bucket.ecommerce_assets.bucket
}

output "users_postgres_rds_endpoint" {
  description = "Private RDS PostgreSQL endpoint for users-api"
  value       = aws_db_instance.users_postgres.address
}

output "products_mysql_rds_endpoint" {
  description = "Private RDS MySQL endpoint for products-api"
  value       = aws_db_instance.products_mysql.address
}

output "autoscaling_group_name" {
  description = "EC2 Auto Scaling Group managing application nodes"
  value       = aws_autoscaling_group.ecommerce_asg.name
}
