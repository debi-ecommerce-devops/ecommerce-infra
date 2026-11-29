resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "ecommerce_assets" {
  bucket = "${var.project_name}-media-backups-${var.environment}-${random_id.bucket_suffix.hex}"

  tags = {
    Name    = "${var.project_name}-s3-storage"
    Purpose = "Product Media Assets and Database Snapshots"
  }
}

resource "aws_s3_bucket_versioning" "ecommerce_assets" {
  bucket = aws_s3_bucket.ecommerce_assets.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "ecommerce_assets" {
  bucket = aws_s3_bucket.ecommerce_assets.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "ecommerce_assets" {
  bucket = aws_s3_bucket.ecommerce_assets.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "ecommerce_assets" {
  bucket = aws_s3_bucket.ecommerce_assets.id

  rule {
    id     = "archive-old-backups"
    status = "Enabled"

    filter {}

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "STANDARD_IA"
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}
