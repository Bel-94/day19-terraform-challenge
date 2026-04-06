# PURPOSE OF THIS FILE:

# This file contains resource blocks written to MATCH existing AWS resources. The workflow is:
# 1. Resource already exists in AWS (created manually or by a previous Terraform run in a different state)
# 2. We write a resource block that describes it exactly
# 3. We run: terraform import <resource_type>.<name> <aws_id>. This adds the resource to THIS state file
# 4. We run: terraform plan
#    Goal: "No changes" — our config matches reality

# Resource 1 — S3 State Bucket
# This is the S3 bucket created on Day 6 to store Terraform state. We are importing it to demonstrate  the import workflow with a resource we know exists.

resource "aws_s3_bucket" "state_bucket" {
  bucket = var.state_bucket_name

  tags = {
    Name      = var.state_bucket_name
    ManagedBy = "Terraform"
    Purpose   = "Remote state storage"
    Day       = "Day 6"
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state_bucket_versioning" {
  bucket = aws_s3_bucket.state_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}


resource "aws_s3_bucket_server_side_encryption_configuration" "state_bucket_encryption" {
  bucket = aws_s3_bucket.state_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


resource "aws_s3_bucket_public_access_block" "state_bucket_pab" {
  bucket = aws_s3_bucket.state_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# Resource 2 — IAM User (belinda.admin)
# This is the IAM user created to run Terraform during  the challenge setup on Day 2.

resource "aws_iam_user" "admin_user" {
  name = var.iam_username
  path = "/"

  tags = {
    Name      = var.iam_username
    ManagedBy = "Terraform"
    Purpose   = "Terraform deployment user"
    Day       = "Day 2"
  }
}
