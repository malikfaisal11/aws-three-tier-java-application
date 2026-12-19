# Local Three-Tier Java Application Deployment

## Overview

This guide documents how to deploy the Java Login Application
locally on Ubuntu using Nginx, Apache Tomcat and MySQL.

## Architecture

```mermaid
flowchart LR
    Browser -->|Port 80| Nginx
    Nginx -->|Port 8080| Tomcat
    Tomcat --> SpringBoot["Spring Boot Application"]
    SpringBoot -->|Port 3306| MySQL
```

## Technology Stack

- Ubuntu 22.04
- OpenJDK 11
- Maven
- Spring Boot 2.7.18
- Apache Tomcat 9
- MySQL 8
- Nginx

## 1. Install Required Packages

```bash
sudo apt update
sudo apt install -y openjdk-11-jdk maven tomcat9 mysql-server nginx git
```

Verify the installations:

```bash
java -version
mvn -v
mysql --version
nginx -v
```

## 2. Configure MySQL

```bash
sudo systemctl enable --now mysql
sudo mysql
```

Create the database and a dedicated application user.
Replace the password placeholder with a unique local password.

```sql
CREATE DATABASE IF NOT EXISTS javaapp;

CREATE USER 'javaapp_local'@'127.0.0.1'
IDENTIFIED BY 'REPLACE_WITH_YOUR_PASSWORD';

EXIT;
```

From the project root, initialize the database:

```bash
sudo mysql javaapp < database/schema.sql
```

Grant the application the required permissions:

```bash
sudo mysql
```

```sql
GRANT SELECT, INSERT ON javaapp.Employee
TO 'javaapp_local'@'127.0.0.1';

EXIT;
```

## 3. Build the Application

```bash
cd Java-Login-App
chmod +x mvnw
./mvnw clean package -DskipTests
```

Verify the WAR file:

```bash
ls -lh target/dptweb-1.0.war
```

Expected result: BUILD SUCCESS.

## 4. Configure Application Environment

Create a local environment file outside the repository:

```bash
sudo touch /etc/tomcat9/javaapp.env
sudo chmod 600 /etc/tomcat9/javaapp.env
sudo nano /etc/tomcat9/javaapp.env
```

Configure the following values:

```properties
DB_HOST=127.0.0.1
DB_USERNAME=javaapp_local
DB_PASSWORD=REPLACE_WITH_YOUR_PASSWORD
```

Configure the Tomcat systemd service:

```bash
sudo systemctl edit tomcat9
```

Add:

```ini
[Service]
EnvironmentFile=/etc/tomcat9/javaapp.env
```

Reload systemd:

```bash
sudo systemctl daemon-reload
```

Never commit real database credentials.

## 5. Deploy the WAR to Tomcat

Ensure no separate Java application is occupying port 8080.

```bash
sudo ss -ltnp | grep ':8080'
```

Deploy from the Java-Login-App directory:

```bash
sudo systemctl stop tomcat9

sudo cp target/dptweb-1.0.war \
  /var/lib/tomcat9/webapps/

sudo systemctl enable tomcat9
sudo systemctl start tomcat9
sudo systemctl status tomcat9 --no-pager
```

Application URL:

http://localhost:8080/dptweb-1.0/

## 6. Configure Nginx Reverse Proxy

Add these location blocks to the appropriate local
Nginx server configuration listening on port 80:

```nginx
location = / {
    return 302 /dptweb-1.0/;
}

location /dptweb-1.0/ {
    proxy_pass http://127.0.0.1:8080;

    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
}
```

Verify and reload Nginx:

```bash
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx
```

Application URL through Nginx:

http://localhost/dptweb-1.0/

## 7. Verify Services

```bash
sudo systemctl is-active nginx
sudo systemctl is-active tomcat9
sudo systemctl is-active mysql
```

## 8. Test the Application

Registration:

http://localhost/dptweb-1.0/register

Login:

http://localhost/dptweb-1.0/login

Register a disposable test user and verify successful login.

## 9. Verify Database Records

```bash
mysql -h 127.0.0.1 -u javaapp_local -p javaapp
```

```sql
SELECT id, first_name, last_name, email, username, regdate
FROM Employee;
```

Verify BCrypt password format:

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

## 10. Troubleshooting

Check Tomcat logs:

```bash
sudo journalctl -u tomcat9 -n 80 --no-pager
```

Check Nginx logs:

```bash
sudo tail -50 /var/log/nginx/error.log
```

Check MySQL status:

```bash
sudo systemctl status mysql --no-pager
```

## Security Improvements

- BCrypt password hashing.
- Prepared SQL statements.
- CSRF protection.
- Spring Security authentication.
- Environment-based database configuration.
- Dedicated database user with restricted permissions.

## Deployment Notes

This guide reflects the final application configuration.
The original local deployment was tested successfully.

The revised database user and environment configuration
should be verified during the next local deployment.

This project is intended for learning and demonstration,
not production hosting.

Automated tests are skipped during WAR packaging.
Manual registration and login tests are required.
