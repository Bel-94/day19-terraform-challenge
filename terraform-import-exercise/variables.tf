variable "state_bucket_name" {
  description = "Name of the existing S3 bucket used for Terraform remote state"
  type        = string
  default     = "belinda-terraform-state-30daychallenge"
}

variable "iam_username" {
  description = "Username of the existing IAM user used to run Terraform"
  type        = string
  default     = "belinda.admin"
}
