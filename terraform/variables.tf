variable "aws_region" {
  description = "AWS region to deploy eCommerce infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project prefix for AWS resources"
  type        = string
  default     = "depi-ecommerce"
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "ec2_instance_type" {
  description = "EC2 instance size for microservice application nodes (Free Tier eligible)"
  type        = string
  default     = "t3.small"
}

variable "ssh_allowed_cidr" {
  description = "CIDR allowed to SSH into EC2 nodes"
  type        = string
  default     = "0.0.0.0/0"
}

variable "rds_instance_class" {
  description = "Instance class for RDS PostgreSQL and MySQL databases"
  type        = string
  default     = "db.t3.micro"
}

variable "postgres_master_username" {
  description = "Master username for Users PostgreSQL RDS"
  type        = string
  default     = "postgres"
}

variable "postgres_master_password" {
  description = "Master password for Users PostgreSQL RDS"
  type        = string
  sensitive   = true
}

variable "mysql_master_username" {
  description = "Master username for Products MySQL RDS"
  type        = string
  default     = "admin"
}

variable "mysql_master_password" {
  description = "Master password for Products MySQL RDS"
  type        = string
  sensitive   = true
}
