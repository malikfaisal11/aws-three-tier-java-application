# ==========================================
# EC2 IAM Role
# ==========================================

resource "aws_iam_role" "ec2" {
  name = "${var.environment}-application-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"

        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name        = "${var.environment}-application-ec2-role"
    Environment = var.environment
  }
}

# ==========================================
# Application Deployment Policy
# ==========================================

resource "aws_iam_role_policy" "s3_read" {
  name = "${var.environment}-application-deployment"
  role = aws_iam_role.ec2.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "s3:GetObject"
        ]

        Resource = "${var.bucket_arn}/${var.artifact_object_key}"
      },
      {
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue"
        ]

        Resource = var.db_secret_arn
      }
    ]
  })
}

# ==========================================
# EC2 Instance Profile
# ==========================================

resource "aws_iam_instance_profile" "ec2" {
  name = "${var.environment}-application-instance-profile"
  role = aws_iam_role.ec2.name
}