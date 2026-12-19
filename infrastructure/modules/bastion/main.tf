
# ==========================================
# Bastion Host - EC2 Instance
# ==========================================

# Latest Amazon Linux 2023 AMI (x86_64)
data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# Bastion EC2 Instance
resource "aws_instance" "main" {
  ami                    = data.aws_ssm_parameter.amazon_linux_2023.value
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = var.public_subnet_id
  vpc_security_group_ids = [var.security_group_id]

  associate_public_ip_address = true

  # Standard CPU credit mode for T3 instances
  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_size           = 8
    volume_type           = "gp3"
    encrypted             = true
    delete_on_termination = true
  }

  tags = {
    Name        = "${var.environment}-bastion"
    Environment = var.environment
    Role        = "Bastion"
  }
}
