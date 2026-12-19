# AWS Three-Tier Java Application Architecture

The project deploys a Spring Boot Java application on AWS
using modular Terraform infrastructure.

## Architecture Diagram

```mermaid
flowchart TD
    User["User / Browser"]
    Admin["DevOps Engineer"]

    subgraph AWS["AWS Cloud - us-east-1"]
        subgraph VPC["VPC - 192.168.0.0/16"]
            IGW["Internet Gateway"]

            subgraph Public["Public Subnets - Two AZs"]
                ALB["Application Load Balancer"]
                Bastion["Bastion Host"]
                NAT["NAT Gateways"]
            end

            subgraph Private["Private Subnets"]
                ASG["Auto Scaling Group"]
                EC2["EC2 - Amazon Linux 2023"]
                Tomcat["Tomcat 9 / Spring Boot Java App"]
                RDS["Amazon RDS MySQL"]
                DB["javaapp / Employee Table"]

                ASG --> EC2
                EC2 --> Tomcat
                RDS --> DB
            end
        end

        S3["S3 - WAR Artifact"]
        IAM["IAM Role and Instance Profile"]
        SM["AWS Secrets Manager"]
        CW["Amazon CloudWatch"]
    end

    User -->|HTTP 80| IGW
    IGW --> ALB
    ALB -->|HTTP 8080| Tomcat
    Tomcat -->|MySQL 3306| RDS

    Admin -->|SSH 22 via IGW| Bastion
    Bastion -->|SSH 22| EC2

    EC2 -->|Outbound access| NAT
    NAT --> IGW

    EC2 -->|Download WAR| S3
    IAM -.->|Permissions| EC2
    EC2 -->|Retrieve DB credentials| SM
    ASG -.->|Metrics| CW
    RDS -.->|Metrics| CW

    Terraform["Terraform Infrastructure as Code"]
    Terraform -.->|Provisions| VPC
    Terraform -.->|Provisions| S3
    Terraform -.->|Provisions| IAM
    Terraform -.->|Provisions| SM
    Terraform -.->|Provisions| CW
```

## Architecture Highlights

- Two Availability Zones with public and private subnets.
- Public Application Load Balancer.
- Private application EC2 instances.
- Auto Scaling Group with configurable capacity.
- Private Amazon RDS MySQL database.
- Bastion host for administrative SSH access.
- Private S3 bucket for WAR deployment artifacts.
- IAM instance profile for AWS service access.
- Secrets Manager for database credentials.
- CloudWatch monitoring and VPC Flow Logs.
- Modular Terraform infrastructure provisioning and cleanup.
