output "eks_cluster_name" {
  description = "EKS cluster name"
  value       = aws_eks_cluster.main.name
}

output "kubeconfig_command" {
  description = "Run this to configure kubectl for the cluster"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.main.name}"
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "s3_bucket_name" {
  description = "Encrypted S3 bucket for product media and backups"
  value       = aws_s3_bucket.ecommerce_assets.bucket
}

output "users_postgres_rds_endpoint" {
  value = aws_db_instance.users_postgres.address
}

output "products_mysql_rds_endpoint" {
  value = aws_db_instance.products_mysql.address
}
