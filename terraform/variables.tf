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

variable "eks_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.33"
}

variable "eks_node_instance_type" {
  description = "Worker node instance type (m7i-flex.large is Free Tier eligible and allows ~29 pods/node)"
  type        = string
  default     = "m7i-flex.large"
}

variable "eks_node_count" {
  description = "Desired number of EKS worker nodes"
  type        = number
  default     = 2
}
