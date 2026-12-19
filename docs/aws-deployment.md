# AWS Three-Tier Java Application Deployment

## 1. Project Overview

This project demonstrates the deployment of a Spring Boot
Java application on AWS using modular Terraform infrastructure.

The architecture separates the web, application and database
tiers and uses private networking for application servers
and the database.

See [Architecture Diagram](architecture.md).

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure as Code |
| AWS CLI | AWS resource management |
| Java 11 | Application build |
| Spring Boot | Application framework |
| Maven | Build and WAR packaging |
| Tomcat 9 | Application server |
| Amazon Linux 2023 | EC2 operating system |
| Amazon EC2 | Application and bastion servers |
| Application Load Balancer | Web traffic distribution |
| Auto Scaling Group | Application instance management |
| Amazon RDS MySQL | Database |
| Amazon S3 | WAR artifact storage |
| AWS IAM | Resource access control |
| AWS Secrets Manager | Database credential retrieval |
| Amazon CloudWatch | Monitoring |

## 3. Infrastructure Design

- AWS Region: us-east-1
- VPC CIDR: 192.168.0.0/16
- Two public subnets across two Availability Zones
- Two private subnets across two Availability Zones
- Internet Gateway
- NAT Gateways for outbound connectivity
- Public Application Load Balancer
- Private application EC2 instances
- Public bastion host
- Private RDS MySQL database
- Private and versioned S3 artifact bucket

The learning environment was tested with one application
instance and one bastion host.

## 4. Prerequisites

- AWS account with appropriate permissions
- AWS CLI v2
- Terraform
- OpenJDK 11
- Git
- Maven or Maven Wrapper
- SSH client

Use your own AWS credentials and avoid using root credentials
for routine infrastructure deployment.

Verify the tools:

```bash
aws --version
terraform version
java -version
mvn -v
```

## 5. Configure AWS Authentication

Configure an AWS CLI profile supported by the Terraform
AWS provider.

Export the profile and region:

```bash
export AWS_PROFILE=your-aws-profile
export AWS_REGION=us-east-1
```

Verify the authenticated AWS identity:

```bash
aws sts get-caller-identity
```

Never commit AWS access keys or credential files.

## 6. Create an EC2 Key Pair

Create a dedicated directory for SSH keys:

```bash
mkdir -p ~/.ssh/aws
chmod 700 ~/.ssh/aws
```

If the key pair does not already exist, create it:

```bash
(
  umask 077
  set -o noclobber
  aws ec2 create-key-pair \
    --key-name javaapp-dev-key \
    --query 'KeyMaterial' \
    --output text \
    > ~/.ssh/aws/javaapp-dev-key.pem
)
```

Verify the key securely:

```bash
chmod 400 ~/.ssh/aws/javaapp-dev-key.pem

aws ec2 describe-key-pairs \
  --key-names javaapp-dev-key
```

Keep the private key outside the repository.

## 7. Build the Java WAR File

From the project root:

```bash
cd Java-Login-App
chmod +x mvnw
./mvnw clean package -DskipTests
```

Verify the artifact:

```bash
ls -lh target/dptweb-1.0.war
sha256sum target/dptweb-1.0.war
```

Expected artifact:

target/dptweb-1.0.war

This command packages the application with automated tests
skipped. Functional testing follows after deployment.

## 8. Configure Terraform Variables

From the Java-Login-App directory:

```bash
cd ../infrastructure
umask 077
cp -n terraform.tfvars.example terraform.tfvars
chmod 600 terraform.tfvars
nano terraform.tfvars
```

Supply your own values for:

- AWS region
- Environment name
- Globally unique S3 bucket name
- WAR object key
- Database name
- Database username
- Database password
- EC2 instance type
- EC2 key pair name
- Allowed SSH CIDR blocks
- Allowed HTTP CIDR blocks

Use javaapp as the database name because the application
currently expects that database name.

Restrict SSH and HTTP access to your own public IP using
a /32 CIDR.

Never commit terraform.tfvars, Terraform state, saved plans
or database passwords.

## 9. Initialize and Validate Terraform

```bash
terraform init
terraform fmt -check -recursive
terraform validate
```

Expected validation result:

Success! The configuration is valid.

## 10. Provision S3 Artifact Storage

The WAR must be uploaded before the application EC2 instances
initialize and attempt to download it.

Create the artifact storage module first:

```bash
terraform plan \
  -target=module.artifacts \
  -out=artifact.tfplan
```

Review and apply the plan:

```bash
terraform apply artifact.tfplan
```

Resource targeting is intentionally used here to bootstrap
artifact storage. It is not a routine deployment practice.

## 11. Upload the WAR to S3

Set BUCKET to the actual bucket name configured in terraform.tfvars:

```bash
BUCKET="your-unique-artifact-bucket-name"
```

Upload the artifact:

```bash
aws s3 cp \
  ../Java-Login-App/target/dptweb-1.0.war \
  "s3://${BUCKET}/releases/dptweb-1.0.war"
```

Verify the uploaded object:

```bash
aws s3 ls "s3://${BUCKET}/releases/"
```

Verify public access protection:

```bash
aws s3api get-public-access-block \
  --bucket "$BUCKET"
```

The artifact bucket must remain private.

## 12. Provision the Complete AWS Infrastructure

```bash
terraform plan -out=full.tfplan
```

Review the proposed resources.

```bash
terraform apply full.tfplan
```

Terraform provisions the networking, security groups,
RDS, IAM roles, bastion host, launch template, Auto Scaling
Group, load balancer and monitoring resources.

RDS and NAT Gateway creation may take several minutes.

Verify the Terraform state:

```bash
terraform state list
```

## 13. Automated Application Bootstrap

The application EC2 launch template uses user data to:

1. Prepare the Amazon Linux 2023 operating system.
2. Install Java and Tomcat 9.
3. Retrieve the WAR artifact from private S3 storage.
4. Retrieve database configuration from Secrets Manager.
5. Configure the application environment.
6. Deploy the WAR into Tomcat.
7. Start and enable the application service.

The EC2 instance uses an IAM instance profile rather than
embedded AWS credentials.

## 14. Verify AWS Resources

Check EC2 instances:

```bash
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=running" \
  --query "Reservations[].Instances[].{Name:Tags[?Key=='Name']|[0].Value,PrivateIP:PrivateIpAddress,PublicIP:PublicIpAddress,Type:InstanceType}" \
  --output table
```

Identify the dev-bastion and dev-web-instance resources.

Check RDS:

```bash
aws rds describe-db-instances \
  --db-instance-identifier dev-database \
  --query "DBInstances[].{Status:DBInstanceStatus,Engine:Engine,Endpoint:Endpoint.Address,Public:PubliclyAccessible}" \
  --output table
```

Check Auto Scaling:

```bash
aws autoscaling describe-auto-scaling-groups \
  --auto-scaling-group-names dev-asg \
  --query "AutoScalingGroups[].{Min:MinSize,Max:MaxSize,Desired:DesiredCapacity,Instances:Instances[].InstanceId}"
```

These names assume the default dev environment.

## 15. Connect Through the Bastion Host

On the local machine, replace the example IP placeholders:

```bash
BASTION_IP="BASTION_PUBLIC_IP"
APP_IP="APPLICATION_PRIVATE_IP"
KEY="$HOME/.ssh/aws/javaapp-dev-key.pem"
```

Copy the database schema onto the private application server:

```bash
scp -i "$KEY" \
  -o "ProxyCommand=ssh -i $KEY -W %h:%p ec2-user@$BASTION_IP" \
  ../database/schema.sql \
  "ec2-user@$APP_IP:~/schema.sql"
```

Connect to the application server:

```bash
ssh -i "$KEY" \
  -o IdentitiesOnly=yes \
  -o "ProxyCommand=ssh -i $KEY -W %h:%p ec2-user@$BASTION_IP" \
  "ec2-user@$APP_IP"
```

The application server has no public IP address.

The private SSH key remains on the local machine.

## 16. Initialize the RDS Database Schema

Inside the private application EC2 instance, install a
compatible MySQL client if it is not already installed:

```bash
sudo dnf install -y mariadb105
```

Download the RDS CA certificate bundle:

```bash
curl -fsS \
  https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem \
  -o ~/global-bundle.pem
```

Replace the following endpoint and username with your
actual RDS configuration:

```bash
mysql \
  -h YOUR_RDS_ENDPOINT \
  -P 3306 \
  -u YOUR_DB_USERNAME \
  --ssl \
  --ssl-ca="$HOME/global-bundle.pem" \
  --ssl-verify-server-cert \
  -p javaapp
```

Enter the database password when prompted.

Inside MySQL, execute the schema file:

```sql
SOURCE /home/ec2-user/schema.sql;
SHOW TABLES;
DESCRIBE Employee;
```

The Employee table must exist before testing registration.

## 17. Verify Tomcat

Inside the application EC2 instance:

```bash
sudo systemctl status tomcat9 --no-pager
```

Test the registration endpoint internally:

```bash
curl -sS -o /dev/null \
  -w 'HTTP Status: %{http_code}\n' \
  http://localhost:8080/dptweb-1.0/register
```

Expected HTTP status: 200.

## 18. Verify the Application Load Balancer

From the local machine:

```bash
aws elbv2 describe-load-balancers \
  --names dev-alb \
  --query "LoadBalancers[].DNSName" \
  --output text
```

Retrieve the target group ARN:

```bash
TG_ARN=$(aws elbv2 describe-target-groups \
  --names dev-tg \
  --query "TargetGroups[0].TargetGroupArn" \
  --output text)
```

Check target health:

```bash
aws elbv2 describe-target-health \
  --target-group-arn "$TG_ARN" \
  --output table
```

Expected target status: healthy.

## 19. Access and Test the Application

Replace ALB_DNS with the actual load balancer DNS name.

Application:

http://ALB_DNS/dptweb-1.0/

Registration:

http://ALB_DNS/dptweb-1.0/register

Login:

http://ALB_DNS/dptweb-1.0/login

Register a disposable test user.

Verify successful registration and authentication.

Use only test credentials because this learning deployment
uses HTTP rather than HTTPS.

## 20. Verify Database Records

Connect to RDS from the private application instance.

```sql
SELECT id, first_name, last_name, email, username, regdate
FROM Employee;
```

Verify the stored BCrypt password format:

```sql
SELECT username,
       CHAR_LENGTH(password) AS password_length,
       CASE
           WHEN LEFT(password, 4) IN ('$2a$', '$2b$', '$2y$')
                AND CHAR_LENGTH(password) = 60
           THEN 'BCrypt format'
           ELSE 'Needs review'
       END AS password_storage
FROM Employee;
```

Do not display password hashes in public screenshots.

## 21. Security Features

- Application servers in private subnets.
- Private RDS database.
- Restricted bastion SSH access.
- Security group-based communication between tiers.
- Private S3 artifact storage.
- IAM instance profile for AWS access.
- Secrets Manager for database configuration.
- BCrypt password hashing.
- Prepared SQL statements.
- CSRF protection.
- IMDSv2 requirement for application instances.

## 22. Deployment Results

The project successfully demonstrated:

- Terraform infrastructure provisioning.
- Java WAR packaging.
- Secure private S3 artifact storage.
- Automated EC2 application bootstrap.
- Bastion-based SSH access.
- RDS connectivity and schema initialization.
- Application access through an ALB.
- Successful user registration and login.
- Database record persistence.
- BCrypt password format verification.
- Direct WAR redeployment on an existing EC2 instance.
- Manual RDS snapshot creation.
- Terraform infrastructure destruction.

## 23. Limitations and Future Improvements

This infrastructure is designed for learning.

Potential production improvements include:

- HTTPS using ACM.
- A dedicated least-privilege RDS application user.
- Managed and encrypted remote Terraform state.
- Automated database migrations.
- CI/CD-based artifact deployment.
- Application log collection and advanced monitoring.
- Automated testing.
- Updated supported application dependencies.
- Multiple application instances and database failover.

The database schema is initialized manually in this version.

AWS service availability, package versions, account
restrictions and pricing should be checked before deploying.

After functional testing, destroy the temporary resources
when no longer required to reduce ongoing AWS usage.
