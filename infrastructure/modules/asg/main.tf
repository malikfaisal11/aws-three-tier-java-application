# ==========================================
# ASG Module
# ==========================================

# Latest Amazon Linux 2023 AMI (x86_64)
data "aws_ssm_parameter" "amazon_linux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ==========================================
# EC2 Launch Template
# ==========================================

resource "aws_launch_template" "main" {
  name_prefix   = "${var.environment}-lt"
  image_id      = data.aws_ssm_parameter.amazon_linux_2023.value
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = var.security_group_ids

  # Prevent surplus CPU credit charges
  credit_specification {
    cpu_credits = "standard"
  }

  # Attach IAM instance profile
  iam_instance_profile {
    name = var.iam_instance_profile_name
  }

  # Require IMDSv2
  metadata_options {
    http_endpoint = "enabled"
    http_tokens   = "required"
  }

  # ==========================================
  # Automatic Application Deployment
  # ==========================================

  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -euo pipefail

    # Update system packages
    dnf update -y

    # Install Java 11, Tomcat 9, AWS CLI and Python
    dnf install -y java-11-amazon-corretto tomcat9 awscli-2 python3

    # Prepare application directory
    mkdir -p /opt/javaapp

    # Download WAR file from private S3 bucket
    aws s3 cp "s3://${var.artifact_bucket_name}/${var.artifact_object_key}" \
      /opt/javaapp/dptweb-1.0.war \
      --region "${var.aws_region}"

    # Prepare protected database configuration directory
    install -d -m 0700 /etc/javaapp

    # Retrieve database credentials from Secrets Manager
    python3 - "${var.db_secret_arn}" "${var.aws_region}" <<'PYTHON'
    import json
    import os
    import subprocess
    import sys

    secret = subprocess.check_output([
        "aws", "secretsmanager", "get-secret-value",
        "--secret-id", sys.argv[1],
        "--region", sys.argv[2],
        "--query", "SecretString",
        "--output", "text",
        "--no-cli-pager"
    ], text=True)

    credentials = json.loads(secret)

    os.umask(0o077)

    with open("/etc/javaapp/database.env", "w") as config:
        for key in ("DB_HOST", "DB_USERNAME", "DB_PASSWORD"):
            value = credentials[key]
            value = value.replace("\\", "\\\\").replace('"', '\\"')
            config.write(f'{key}="{value}"\n')

    os.chmod("/etc/javaapp/database.env", 0o600)
    PYTHON

    # Configure Tomcat environment variables
    mkdir -p /etc/systemd/system/tomcat9.service.d

    cat > /etc/systemd/system/tomcat9.service.d/javaapp.conf <<'CONFIG'
    [Service]
    EnvironmentFile=/etc/javaapp/database.env
    CONFIG

    # Verify Tomcat deployment directory
    test -d /usr/share/tomcat9/webapps

    # Deploy Java WAR into Tomcat
    install -m 0644 /opt/javaapp/dptweb-1.0.war \
      /usr/share/tomcat9/webapps/dptweb-1.0.war

    # Enable and start Tomcat
    systemctl daemon-reload
    systemctl enable tomcat9
    systemctl restart tomcat9

    EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name        = "${var.environment}-web-instance"
      Environment = var.environment
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ==========================================
# Auto Scaling Group
# ==========================================

resource "aws_autoscaling_group" "main" {
  name                = "${var.environment}-asg"
  vpc_zone_identifier = var.private_subnet_ids
  target_group_arns   = var.target_group_arns

  health_check_type         = "ELB"
  health_check_grace_period = 600

  min_size         = var.min_size
  max_size         = var.max_size
  desired_capacity = var.desired_capacity

  launch_template {
    id      = aws_launch_template.main.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.environment}-web-instance"
    propagate_at_launch = true
  }

  tag {
    key                 = "Environment"
    value               = var.environment
    propagate_at_launch = true
  }
}