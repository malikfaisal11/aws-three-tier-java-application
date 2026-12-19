
variable "environment" {
  description = "Environment name"
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "allowed_ssh_cidr_blocks" {
  description = "Public IP CIDR blocks allowed to SSH to bastion host"
  type        = list(string)

  validation {
    condition     = length(var.allowed_ssh_cidr_blocks) > 0
    error_message = "At least one trusted SSH CIDR block must be provided."
  }
}

variable "allowed_http_cidr_blocks" {
  description = "Public IP CIDR blocks allowed to access the ALB"
  type        = list(string)
}
