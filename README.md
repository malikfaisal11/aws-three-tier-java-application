# AWS Three-Tier Java Application | DevOps Portfolio

![AWS](https://img.shields.io/badge/AWS-Cloud-FF9900)
![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA)
![Java](https://img.shields.io/badge/Java-11-ED8B00)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-2.7.18-6DB33F)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1)
![Tomcat](https://img.shields.io/badge/Tomcat-9-F8DC75)
![Linux](https://img.shields.io/badge/Linux-Ubuntu%20%7C%20Amazon%20Linux-FCC624)

## Project Overview

This DevOps portfolio project demonstrates the end-to-end
deployment of a three-tier Java web application on AWS
using modular Terraform Infrastructure as Code.

The application supports user registration and authentication
using Spring Boot, Spring Security, JSP and MySQL.

The project covers local deployment, cloud infrastructure
provisioning, application packaging, artifact management,
networking, security, troubleshooting, database backup
and infrastructure cleanup.

**Deployment status:** Successfully deployed and functionally
tested. Temporary AWS resources were destroyed after testing
to minimize unnecessary cloud costs.

## Project Objectives

- Deploy a Java application locally on Ubuntu.
- Provision AWS infrastructure using Terraform modules.
- Separate web, application and database tiers.
- Deploy application instances in private subnets.
- Store application artifacts in a private S3 bucket.
- Configure IAM roles and Secrets Manager integration.
- Implement application security improvements.
- Troubleshoot real deployment and infrastructure issues.
- Manage infrastructure lifecycle and cloud consumption.

## AWS Architecture

```mermaid
flowchart TD
    User["User / Browser"]

    subgraph AWS["AWS Cloud - us-east-1"]
        subgraph VPC["VPC"]
            subgraph Public["Public Subnets"]
                ALB["Application Load Balancer"]
                Bastion["Bastion Host"]
                NAT["NAT Gateways"]
            end

            subgraph Private["Private Subnets"]
                ASG["Auto Scaling Group"]
                App["EC2 / Tomcat / Spring Boot"]
                RDS["Amazon RDS MySQL"]

                ASG --> App
                App -->|Port 3306| RDS
            end
        end

        S3["Amazon S3"]
        IAM["AWS IAM"]
        SM["Secrets Manager"]
        CW["CloudWatch"]
    end

    User -->|HTTP 80| ALB
    ALB -->|HTTP 8080| App
    Bastion -->|SSH 22| App
    App --> NAT
    App -->|WAR download| S3
    App -->|Database credentials| SM
    IAM -.-> App
    ASG -.-> CW
    RDS -.-> CW
```

For the detailed architecture, see
[Architecture Documentation](docs/architecture.md).

## Technology Stack

| Technology | Purpose |
|---|---|
| Terraform | Infrastructure provisioning |
| AWS CLI | Cloud resource management |
| Amazon EC2 | Application and bastion servers |
| Amazon VPC | Network isolation |
| Application Load Balancer | Web traffic distribution |
| Auto Scaling Group | Application instance management |
| Amazon RDS MySQL | Relational database |
| Amazon S3 | Versioned WAR artifact storage |
| AWS IAM | Resource access permissions |
| AWS Secrets Manager | Database credential management |
| Amazon CloudWatch | Infrastructure monitoring |
| Java 11 | Application build environment |
| Spring Boot | Application framework |
| Spring Security | Authentication and security |
| Apache Tomcat 9 | Application server |
| Maven | Build and packaging |
| Nginx | Local reverse proxy |
| Git and GitHub | Version control |

## Infrastructure as Code

The Terraform configuration uses reusable modules:

| Module | Responsibility |
|---|---|
| vpc | VPC, subnets, routes, NAT and Internet Gateway |
| security | Security groups and network access |
| alb | Application Load Balancer and target group |
| asg | Launch template and Auto Scaling Group |
| rds | Private MySQL database |
| bastion | Administrative SSH access |
| artifacts | Private S3 artifact storage |
| iam | EC2 role and instance profile |
| monitoring | CloudWatch resources |

Database credentials are configured using Terraform
variables and AWS Secrets Manager.

## Repository Structure

```text
aws-three-tier-java-application/
├── README.md
├── .gitignore
├── Java-Login-App/
│   ├── src/
│   ├── .mvn/
│   ├── mvnw
│   ├── mvnw.cmd
│   └── pom.xml
├── infrastructure/
│   ├── main.tf
│   ├── variables.tf
│   ├── secrets.tf
│   ├── terraform.tfvars.example
│   ├── .terraform.lock.hcl
│   └── modules/
├── database/
│   └── schema.sql
└── docs/
    ├── architecture.md
    ├── local-deployment.md
    ├── aws-deployment.md
    ├── troubleshooting.md
    ├── cleanup.md
    └── screenshots/
```

## Deployment Workflow

```mermaid
flowchart LR
    A[Java Source Code] --> B[Maven Build]
    B --> C[WAR Artifact]
    C --> D[Amazon S3]
    D --> E[EC2 Bootstrap]
    E --> F[Tomcat Deployment]
    F --> G[ALB]
    F --> H[RDS MySQL]
```

The application WAR is built locally and uploaded to a
private S3 bucket. EC2 user data retrieves the deployment
artifact and database configuration using IAM permissions.

The application is deployed on Tomcat and accessed through
the Application Load Balancer.

## Build Instructions

```bash
cd Java-Login-App
chmod +x mvnw
./mvnw clean package -DskipTests
```

Generated WAR artifact:

```text
target/dptweb-1.0.war
```

This build command skips automated tests.
Manual functional tests were performed during AWS deployment.

## Terraform Deployment

```bash
cd infrastructure

terraform init
terraform fmt -check -recursive
terraform validate
```

Configure your own AWS profile and create a private
terraform.tfvars file from terraform.tfvars.example.

The S3 artifact bucket must be provisioned and the WAR
uploaded before initializing the application servers.

Follow the complete deployment sequence in the
[AWS Deployment Guide](docs/aws-deployment.md).

## Security Improvements

The Java application and AWS infrastructure were improved
to demonstrate practical security controls.

### Application Security

- BCrypt password hashing instead of plaintext passwords.
- Prepared SQL statements.
- CSRF protection for registration and login forms.
- Spring Security authentication.
- Environment-based database configuration.
- Generic application errors with server-side diagnostics.

### Infrastructure Security

- Private application EC2 instances.
- Private Amazon RDS database.
- Restricted bastion SSH access.
- Security group-based access between tiers.
- Private S3 artifact bucket.
- IAM instance profile with scoped permissions.
- AWS Secrets Manager integration.
- IMDSv2 enforcement for application instances.

Terraform state files, actual variable files, credentials,
private keys and generated WAR files are excluded from Git.

## Deployment Evidence

### VPC Resource Map

![VPC Resource Map](docs/screenshots/vpc-resource-map.png)

### EC2 Application and Bastion Instances

![EC2 Instances](docs/screenshots/ec2-instances.png)

### Application Load Balancer

![Application Load Balancer](docs/screenshots/application-load-balancer.png)

### Application Load Balancer Target Groups

![Target Groups](docs/screenshots/target-groups.png)

### Auto Scaling Group

![Auto Scaling Group](docs/screenshots/auto-scaling-group.png)

### Amazon RDS Database

![RDS Database](docs/screenshots/databases.png)

### S3 Application Artifact

![S3 Artifacts](docs/screenshots/s3-artifacts.png)

### Application Registration

![Registration](docs/screenshots/registration.png)

### Successful Application Login

![Successful Login](docs/screenshots/login-success.png)

### CloudWatch Monitoring

![CloudWatch](docs/screenshots/cloud-watch.png)

### Additional Infrastructure Evidence

- [Public and private subnets](docs/screenshots/subnets.png)
- [Internet Gateway](docs/screenshots/internet-gateway.png)
- [Route tables](docs/screenshots/route-table.png)
- [NAT Gateways](docs/screenshots/nat-gateways.png)
- [Security groups](docs/screenshots/security-groups.png)
- [Launch templates](docs/screenshots/launch-templates.png)
- [IAM role](docs/screenshots/iam-role.png)
- [Secrets Manager](docs/screenshots/secrets-manager.png)
- [RDS snapshot](docs/screenshots/rds-snapshot.png)
- [Snapshot information](docs/screenshots/snapshots.png)
- [Application login page](docs/screenshots/app-login-page.png)

## Testing Results

| Test | Result |
|---|---|
| Maven WAR packaging | Passed |
| Terraform validation | Passed |
| AWS infrastructure provisioning | Passed |
| Bastion SSH connectivity | Passed |
| Private application deployment | Passed |
| ALB target health | Healthy |
| RDS database connectivity | Passed |
| User registration | Passed |
| User authentication | Passed |
| Database record persistence | Passed |
| BCrypt password format verification | Passed |
| Manual WAR redeployment | Passed |
| RDS snapshot creation | Passed |
| Terraform infrastructure destruction | Passed |

Two registered test users were verified in RDS,
and both stored passwords matched the BCrypt hash format.

## Challenges and Troubleshooting

The project involved practical troubleshooting across
multiple infrastructure and application layers:

- Port 8080 conflicts.
- Nginx reverse proxy connectivity.
- Spring Security HTTP 403 errors.
- Missing CSRF tokens.
- AWS credential configuration.
- Terraform module errors.
- AWS provider compatibility.
- Maven Wrapper failures.
- RDS Free Tier restrictions.
- ALB target health.
- Stale application artifacts.
- JDBC database connectivity.
- Application redeployment without EC2 replacement.

See the [Troubleshooting Guide](docs/troubleshooting.md)
for detailed investigations and solutions.

## Infrastructure Cleanup

All 46 Terraform-managed resources were successfully destroyed
after testing.

```text
Apply complete! Resources: 0 added, 0 changed, 46 destroyed.
```

The manually created RDS snapshot and EC2 key pair
were also removed.

Major remaining resources were checked in the deployment
region to minimize unnecessary cloud consumption.

See the [Cleanup and Cost Management Guide](docs/cleanup.md).

## Documentation

| Document | Description |
|---|---|
| [Architecture](docs/architecture.md) | AWS architecture and service relationships |
| [Local Deployment](docs/local-deployment.md) | Ubuntu deployment instructions |
| [AWS Deployment](docs/aws-deployment.md) | Complete cloud deployment workflow |
| [Troubleshooting](docs/troubleshooting.md) | Technical issues and solutions |
| [Cleanup](docs/cleanup.md) | Infrastructure destruction and cost management |
| [Database Schema](database/schema.sql) | Reusable MySQL table structure |

## Future Improvements

- Implement an automated CI/CD pipeline.
- Configure HTTPS using AWS Certificate Manager.
- Use encrypted remote Terraform state.
- Automate database schema migrations.
- Configure dedicated least-privilege RDS application access.
- Integrate application log collection.
- Implement automated application and infrastructure tests.
- Upgrade legacy framework and dependency versions.
- Evaluate container-based deployment.
- Improve application availability and database resilience.

## Project Contributions

This portfolio project builds upon an existing Java
application and Terraform infrastructure template.

My contributions include:

- Local application deployment and configuration.
- Terraform module corrections and integration.
- AWS networking and infrastructure deployment.
- S3 artifact storage and IAM integration.
- Secrets Manager configuration.
- Application security improvements.
- Maven Wrapper repair.
- Database schema initialization.
- Application troubleshooting and functional testing.
- Backup demonstration and infrastructure cleanup.
- Technical documentation and deployment evidence.

## Portfolio Maintainer

**Faisal Malik**

DevOps and Cloud Infrastructure Portfolio Project

GitHub: [malikfaisal11](https://github.com/malikfaisal11)

## Acknowledgments

This project is based on DevOps-Project-01 from
[Harshhaa's DevOps Projects](https://github.com/NotHarshhaa/DevOps-Projects).

The original application and infrastructure served as
the foundation for my hands-on DevOps learning.

### My Contributions

- Local deployment using Ubuntu, Nginx, Tomcat and MySQL.
- Terraform module improvements and configuration fixes.
- Amazon Linux 2023 integration.
- S3-based WAR artifact deployment.
- IAM roles and EC2 instance profiles.
- AWS Secrets Manager integration.
- Bastion host implementation.
- Spring Security authentication improvements.
- BCrypt password hashing and SQL injection prevention.
- AWS infrastructure deployment and troubleshooting.
- Application registration and login verification.
- AWS resource cleanup and cost management.
- Architecture diagrams and deployment documentation.