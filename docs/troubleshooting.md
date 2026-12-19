# Troubleshooting Guide

## Overview

This document describes the technical challenges encountered
during the local and AWS deployment of the three-tier Java
application, together with the diagnostic steps and solutions.

## 1. Port 8080 Already in Use

### Error

Spring Boot failed to start because port 8080 was already occupied.

### Investigation

```bash
sudo ss -tulpn | grep ':8080'
sudo lsof -i :8080
```

### Solution

Identified the process using port 8080 and avoided running
embedded Spring Boot and external Tomcat on the same port.

### Lesson Learned

Always verify service ports before starting applications.

## 2. HTTP 403 Forbidden

### Error

Registration and login requests returned HTTP 403.

### Investigation

Reviewed Spring Security configuration, JSP forms and
CSRF protection.

### Solution

- Created a custom SecurityConfig.java.
- Configured public login and registration endpoints.
- Retained CSRF protection.
- Added CSRF tokens to both JSP forms.
- Configured correct form action paths.

### Lesson Learned

CSRF protection should be properly integrated into forms
rather than disabled as a permanent solution.

## 3. Nginx Connection Refused

### Error

The application was accessible through Tomcat, but not through
Nginx on port 80.

### Investigation

```bash
sudo systemctl status nginx
sudo nginx -t
ls -l /etc/nginx/sites-enabled/
```

### Solution

Created and enabled the required Nginx reverse proxy
configuration, validated it and reloaded the service.

### Lesson Learned

A valid Nginx configuration does not necessarily mean that
the required site configuration is enabled.

## 4. Invalid AWS Credentials

### Error

AWS CLI returned InvalidClientTokenId and AuthFailure.

### Investigation

```bash
aws configure list
aws sts get-caller-identity
```

### Solution

Reconfigured AWS authentication and verified the active
profile before running infrastructure commands.

Also corrected an invalid AWS region configuration.

### Lesson Learned

Verify AWS identity, profile and region before provisioning
or destroying resources.

## 5. Terraform Duplicate Output Definitions

### Error

Terraform initialization failed because some module outputs
were defined more than once.

### Solution

Removed duplicate output declarations from variables.tf
and retained the definitions in outputs.tf.

### Lesson Learned

Each Terraform output must have a unique name within its module.

## 6. Terraform Variable Validation Error

### Error

Variable validation referenced other input variables in a
Terraform version that did not support that configuration.

### Solution

Removed the incompatible cross-variable validation and
validated the corrected configuration.

### Lesson Learned

Terraform language features must match the installed version.

## 7. AWS Provider Compatibility

### Error

The AWS provider rejected the domain argument of the
aws_eip resource.

### Solution

Used the compatible vpc argument for the installed
AWS provider version 4.67.0.

### Lesson Learned

Check provider versions before applying configuration examples
written for newer releases.

## 8. Terraform Authentication Failure

### Error

Terraform could not find valid AWS credential sources even
though AWS CLI authentication worked.

### Solution

Configured an AWS credential profile compatible with the
Terraform AWS provider and verified authentication.

### Lesson Learned

AWS CLI and Terraform must use compatible credential sources.

## 9. Maven Build Failure

### Error

Maven tests failed because the DB_HOST environment variable
was not available when loading the Spring application context.

### Solution

Packaged the WAR using:

```bash
mvn clean package -DskipTests
```

Database configuration was supplied at application runtime.

### Lesson Learned

Build-time and runtime configuration should be separated.
Automated test configuration remains a future improvement.

## 10. Missing Maven Wrapper Files

### Error

The mvnw command failed because Maven Wrapper supporting
files were missing.

### Solution

Recreated the wrapper:

```bash
mvn org.apache.maven.plugins:maven-wrapper-plugin:3.3.4:wrapper \
  -Dtype=only-script

chmod +x mvnw
./mvnw -v
```

### Result

Maven Wrapper successfully executed and packaged the WAR.

## 11. RDS Free Tier Backup Restriction

### Error

AWS rejected the RDS instance creation because the configured
backup retention period exceeded the account restriction.

### Solution

Changed backup retention from seven days to one day.

Generated a new Terraform plan and applied the remaining
infrastructure changes.

### Lesson Learned

AWS account restrictions must be considered during
infrastructure design.

## 12. ALB Unhealthy Target

### Error

The Application Load Balancer initially reported an unhealthy
application target.

### Investigation

- Checked EC2 instance state.
- Verified Tomcat service status.
- Checked application port 8080.
- Verified the deployed WAR.
- Checked database configuration.
- Inspected ALB target health.

### Result

The application target became healthy after application
initialization.

### Lesson Learned

An EC2 instance being in the running state does not
necessarily mean the application is ready to receive traffic.

## 13. Stale JSP Files After WAR Update

### Error

Registration continued returning HTTP 403 after uploading
an updated WAR.

### Investigation

Compared the local WAR checksum with the deployed WAR and
inspected JSP files inside the archive.

```bash
sha256sum target/dptweb-1.0.war

unzip -p target/dptweb-1.0.war pages/register.jsp
```

### Solution

Saved the updated JSP files, rebuilt the WAR, verified
its contents and uploaded the corrected artifact to S3.

### Lesson Learned

Verify artifact contents before deployment instead of
assuming every source code change was included.

## 14. Registration Database Failure

### Error

Registration returned a generic database failure message.

### Solution

- Explicitly initialized the MySQL JDBC driver using
  com.mysql.cj.jdbc.Driver.
- Added safe SQL error logging.
- Rebuilt and uploaded the WAR.
- Redeployed the application.

### Result

Registration and login succeeded.

### Lesson Learned

Database connection problems require application-level
diagnostics, even when direct database connectivity works.

Explicit JDBC initialization was a plausible contributing
fix, but the original SQL exception was not captured and
the exact root cause was not conclusively established.

## 15. Manual Redeployment Without EC2 Replacement

### Challenge

Restarting Tomcat could cause ALB health checks to fail
and trigger Auto Scaling instance replacement.

### Solution

Temporarily suspended the HealthCheck and ReplaceUnhealthy
processes, backed up the previous WAR, deployed the new WAR
and restarted Tomcat.

After confirming a healthy ALB target, resumed both
Auto Scaling processes.

### Result

The existing EC2 instance was retained and application
registration and login succeeded.

### Lesson Learned

Application maintenance must account for automated
infrastructure health management.

This approach was used for the learning environment.
Production environments generally benefit from automated
rolling deployments.

## 16. Repository Security Issues

### Findings

- Legacy hardcoded Artifactory credentials.
- Incomplete Maven Wrapper.
- Incorrectly created .gitignore directory.

### Solution

- Removed the unused settings.xml file.
- Removed obsolete Artifactory references from pom.xml.
- Repaired the Maven Wrapper.
- Created a proper root .gitignore file.
- Excluded Terraform state, plan files, private keys,
  generated artifacts and actual variable files.

Previously committed credentials must be treated as
exposed and revoked or rotated by their owner if valid.

## 17. Final Outcome

The application was successfully deployed and tested.

Verified outcomes:

- Healthy Application Load Balancer target.
- Successful user registration.
- Successful user authentication.
- Database record persistence.
- BCrypt password format verification.
- Successful manual application redeployment.
- Successful Terraform destruction of 46 resources.

The project demonstrated practical troubleshooting across
application, operating system, database, networking,
security and infrastructure layers.