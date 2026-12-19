
# ==========================================
# ASG Module Variables
# ==========================================

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "private_subnet_ids" {
  description = "List of private subnet IDs"
  type        = list(string)
}

variable "security_group_ids" {
  description = "List of application security group IDs"
  type        = list(string)
}

variable "target_group_arns" {
  description = "List of ALB target group ARNs"
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
}

variable "key_name" {
  description = "EC2 key pair name"
  type        = string
}

variable "min_size" {
  description = "Minimum size of ASG"
  type        = number
}

variable "max_size" {
  description = "Maximum size of ASG"
  type        = number
}

variable "desired_capacity" {
  description = "Desired capacity of ASG"
  type        = number
}

variable "iam_instance_profile_name" {
  description = "IAM instance profile attached to application EC2 instances"
  type        = string
}
variable "artifact_bucket_name" {
  description = "S3 bucket containing the application WAR file"
  type        = string
}

variable "artifact_object_key" {
  description = "S3 object key of the application WAR file"
  type        = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "db_secret_arn" {
  description = "ARN of the database credentials secret"
  type        = string
}