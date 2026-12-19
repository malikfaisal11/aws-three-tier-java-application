
variable "environment" {
  description = "Environment name"
  type        = string
}

variable "bucket_arn" {
  description = "ARN of the S3 artifact bucket"
  type        = string
}

variable "artifact_object_key" {
  description = "S3 object key of the WAR file"
  type        = string
}

variable "db_secret_arn" {
  description = "ARN of the database credentials secret"
  type        = string
}