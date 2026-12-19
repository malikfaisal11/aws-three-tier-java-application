
terraform {
  required_version = ">= 1.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# ==========================================
# VPC Module
# ==========================================

module "vpc" {
  source = "./modules/vpc"

  environment     = var.environment
  vpc_cidr        = var.vpc_cidr
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
  azs             = var.availability_zones
}

# ==========================================
# Security Module
# ==========================================

module "security" {
  source = "./modules/security"

  environment              = var.environment
  vpc_id                   = module.vpc.vpc_id
  allowed_ssh_cidr_blocks  = var.allowed_ssh_cidr_blocks
  allowed_http_cidr_blocks = var.allowed_http_cidr_blocks
}
# ==========================================
# RDS Module
# ==========================================

module "rds" {
  source = "./modules/rds"

  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.security.db_security_group_id]
  db_name            = var.db_name
  db_username        = var.db_username
  db_password        = var.db_password
}

# ==========================================
# S3 Artifact Storage Module
# ==========================================

module "artifacts" {
  source = "./modules/artifacts"

  environment = var.environment
  bucket_name = var.artifact_bucket_name
}

# ==========================================
# Application EC2 IAM Module
# ==========================================

module "iam" {
  source = "./modules/iam"

  environment         = var.environment
  bucket_arn          = module.artifacts.bucket_arn
  artifact_object_key = var.artifact_object_key
  db_secret_arn       = aws_secretsmanager_secret.database.arn
}

# ==========================================
# Application Load Balancer Module
# ==========================================

module "alb" {
  source = "./modules/alb"

  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  public_subnets    = module.vpc.public_subnet_ids
  security_group_id = module.security.alb_security_group_id
}

# ==========================================
# Auto Scaling Group Module
# ==========================================

module "asg" {
  source = "./modules/asg"

  environment               = var.environment
  private_subnet_ids        = module.vpc.private_subnet_ids
  security_group_ids        = [module.security.app_security_group_id]
  target_group_arns         = [module.alb.target_group_arn]
  instance_type             = var.instance_type
  key_name                  = var.key_name
  min_size                  = var.asg_min_size
  max_size                  = var.asg_max_size
  desired_capacity          = var.asg_desired_capacity
  iam_instance_profile_name = module.iam.instance_profile_name
  db_secret_arn             = aws_secretsmanager_secret.database.arn

  # S3 application artifact configuration
  artifact_bucket_name = module.artifacts.bucket_name
  artifact_object_key  = var.artifact_object_key
  aws_region           = var.aws_region

  # Resource dependencies
  depends_on = [
    module.vpc,
    module.iam,
    aws_secretsmanager_secret_version.database
  ]
}

# ==========================================
# Bastion Host Module
# ==========================================

module "bastion" {
  source = "./modules/bastion"

  environment       = var.environment
  instance_type     = var.instance_type
  key_name          = var.key_name
  public_subnet_id  = module.vpc.public_subnet_ids[0]
  security_group_id = module.security.bastion_security_group_id
}

# ==========================================
# CloudWatch Monitoring Module
# ==========================================

module "monitoring" {
  source = "./modules/monitoring"

  environment     = var.environment
  rds_instance_id = module.rds.rds_instance_id
  asg_name        = module.asg.asg_name
}
