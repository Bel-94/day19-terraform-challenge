# -------------------------------------------------------
# day19/terraform-import-exercise/outputs.tf
# -------------------------------------------------------

output "state_bucket_arn" {
  description = "ARN of the imported S3 state bucket"
  value       = aws_s3_bucket.state_bucket.arn
}

output "state_bucket_region" {
  description = "Region where the state bucket lives"
  value       = aws_s3_bucket.state_bucket.region
}

output "iam_user_arn" {
  description = "ARN of the imported IAM user"
  value       = aws_iam_user.admin_user.arn
}

output "import_summary" {
  description = "Summary of all imported resources"
  value = {
    s3_bucket  = aws_s3_bucket.state_bucket.id
    iam_user   = aws_iam_user.admin_user.name
    managed_by = "Terraform — imported on Day 19"
  }
}
