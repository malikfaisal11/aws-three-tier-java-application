# AWS Infrastructure Cleanup and Cost Management

## 1. Overview

This document explains how to safely remove the temporary
AWS infrastructure after completing application deployment
and functional testing.

The project follows this lifecycle:

```mermaid
flowchart LR
    A[Provision] --> B[Deploy]
    B --> C[Test]
    C --> D[Capture Evidence]
    D --> E[Destroy]
    E --> F[Verify Cleanup]
```

## 2. Pre-Destruction Checklist

- Verify successful application registration and login.
- Verify records in the RDS database.
- Capture portfolio screenshots.
- Preserve local source code and the working WAR.
- Preserve reusable Terraform configuration.
- Determine whether database backups are required.

Infrastructure destruction permanently removes deployed
resources and may permanently delete application data.

## 3. Optional RDS Snapshot

A manual RDS snapshot can be created to demonstrate
database backup management.

```bash
aws rds create-db-snapshot \
  --db-instance-identifier dev-database \
  --db-snapshot-identifier javaapp-portfolio-backup
```

Wait until the snapshot becomes available:

```bash
aws rds wait db-snapshot-available \
  --db-snapshot-identifier javaapp-portfolio-backup
```

Verify the snapshot:

```bash
aws rds describe-db-snapshots \
  --snapshot-type manual \
  --output table
```

For this project, snapshot creation was demonstrated
successfully. Database restoration was not performed.

Retained snapshots may consume credits or generate charges.

## 4. Configure AWS Authentication

From the project root:

```bash
cd infrastructure

export AWS_PROFILE=your-aws-profile
export AWS_REGION=us-east-1
```

Verify the correct AWS account:

```bash
aws sts get-caller-identity
```

Verify the resources managed by Terraform:

```bash
terraform state list
```

Do not delete Terraform state before destroying the
infrastructure.

## 5. Empty the Versioned S3 Artifact Bucket

Set the bucket name to the dedicated project bucket:

```bash
BUCKET="your-unique-artifact-bucket-name"
```

List object versions and delete markers:

```bash
aws s3api list-object-versions \
  --bucket "$BUCKET" \
  --query '{Versions:Versions,DeleteMarkers:DeleteMarkers}'
```

Every object version must be removed before the bucket
can be deleted.

For each reviewed object version or delete marker:

```bash
aws s3api delete-object \
  --bucket "$BUCKET" \
  --key "releases/dptweb-1.0.war" \
  --version-id "ACTUAL_VERSION_ID"
```

Replace the object key and version ID with the actual values.

Alternatively, empty the dedicated bucket using the
AWS S3 console.

Verify that no object versions or delete markers remain:

```bash
aws s3api list-object-versions \
  --bucket "$BUCKET" \
  --query '{Versions:Versions,DeleteMarkers:DeleteMarkers}'
```

Do not manually delete the bucket itself.
Terraform will remove it.

## 6. Generate Terraform Destroy Plan

```bash
umask 077
terraform plan -destroy -out=destroy.tfplan
```

Review the planned destruction:

```bash
terraform show -no-color destroy.tfplan \
  | grep -E '^  # |^Plan:'
```

Confirm that only the intended project resources are
scheduled for deletion.

## 7. Destroy AWS Infrastructure

After reviewing the destroy plan:

```bash
terraform apply destroy.tfplan
```

Terraform removes resources according to their dependencies.

RDS database and NAT Gateway deletion may take several minutes.

The actual project destruction completed successfully:

Apply complete! Resources: 0 added, 0 changed, 46 destroyed.

## 8. Verify Terraform State

```bash
terraform state list
terraform state list | wc -l
```

An empty state list indicates that no resources remain
managed in the current state.

## 9. Delete the Manual RDS Snapshot

If the optional project snapshot was created and no
longer needs to be retained:

```bash
aws rds delete-db-snapshot \
  --db-snapshot-identifier javaapp-portfolio-backup
```

Verify snapshots:

```bash
aws rds describe-db-snapshots \
  --snapshot-type manual \
  --output table
```

Check retained automated backups:

```bash
aws rds describe-db-instance-automated-backups \
  --output table
```

Snapshot deletion permanently removes the backup.

## 10. Delete the Manually Created EC2 Key Pair

If the project key pair is no longer required:

```bash
aws ec2 delete-key-pair \
  --key-name javaapp-dev-key
```

Verify:

```bash
aws ec2 describe-key-pairs --output table
```

Deleting the AWS key pair does not delete the
locally stored private key.

## 11. Verify Remaining AWS Resources

### EC2 instances

```bash
aws ec2 describe-instances \
  --filters "Name=instance-state-name,Values=pending,running,stopping,stopped" \
  --output table
```

### EBS volumes

```bash
aws ec2 describe-volumes --output table
```

### Elastic IP addresses

```bash
aws ec2 describe-addresses --output table
```

### RDS databases

```bash
aws rds describe-db-instances --output table
```

### S3 buckets

```bash
aws s3 ls
```

### Load balancers

```bash
aws elbv2 describe-load-balancers --output table
```

### NAT Gateways

```bash
aws ec2 describe-nat-gateways \
  --filter "Name=state,Values=pending,available,deleting,failed" \
  --output table
```

### Auto Scaling Groups

```bash
aws autoscaling describe-auto-scaling-groups \
  --query "AutoScalingGroups[].AutoScalingGroupName"
```

### CloudWatch log groups

```bash
aws logs describe-log-groups \
  --query "logGroups[].logGroupName"
```

### VPCs

```bash
aws ec2 describe-vpcs --output table
```

Verify resources in the deployment region and check other
AWS regions if those regions were used.

Do not delete unrelated AWS resources.

## 12. AWS Billing and Cost Management

Review the following AWS console sections:

- Billing and Cost Management
- Bills
- Cost Explorer
- AWS Credits
- AWS Free Tier

Billing information may take time to reflect resource deletion.

A billing forecast is an estimate rather than proof that
resources are currently running.

## 13. Cost Optimization Practices

- Use appropriately sized EC2 and RDS instances.
- Restrict infrastructure runtime to learning requirements.
- Review NAT Gateway and load balancer costs.
- Avoid unnecessary instance replacements.
- Remove unneeded snapshots and storage.
- Monitor AWS credits and account limitations.
- Destroy temporary infrastructure after testing.

## 14. Preserve Local Project Files

Infrastructure destruction does not require deleting:

- Java application source code.
- Terraform modules and configuration.
- Database schema.
- Deployment documentation.
- Portfolio screenshots.
- Local WAR artifact.
- GitHub repository.

State files, plans, private keys and actual variable files
must remain excluded from GitHub.

## 15. Verified Cleanup Results

The project successfully demonstrated:

| Resource | Result |
|---|---|
| Terraform-managed resources | 46 destroyed |
| EC2 instances | Removed |
| EBS volumes | None remaining in deployment region |
| RDS instance | Removed |
| RDS manual snapshot | Removed |
| Retained automated backups | None listed |
| S3 artifact bucket | Removed |
| NAT Gateways | No active project gateways |
| Elastic IP addresses | None remaining |
| Application Load Balancer | Removed |
| Manually created EC2 key pair | Removed |

Verification was performed for the project deployment.
This does not constitute an account-wide audit of every
possible AWS service and region.
