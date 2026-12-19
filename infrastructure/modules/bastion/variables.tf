
# ==========================================
# Bastion Module Variables
# ==========================================

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type for Bastion"
  type        = string
}

variable "key_name" {
  description = "EC2 SSH key pair name"
  type        = string
}

variable "public_subnet_id" {
  description = "Public subnet ID for Bastion"
  type        = string
}

variable "security_group_id" {
  description = "Bastion security group ID"
  type        = string
}
