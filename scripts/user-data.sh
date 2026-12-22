#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="ap-south-1"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [user-data] $*"
}

log "Starting initial EC2 provisioning for production-app..."

export DEBIAN_FRONTEND=noninteractive

log "Updating apt package indexes..."
apt-get update -y

log "Installing OpenJDK 21, Nginx, Ruby, and utility dependencies..."
apt-get install -y openjdk-21-jdk-headless nginx ruby-full wget curl unzip jq

log "Enabling and starting Nginx..."
systemctl enable nginx
systemctl start nginx

log "Ensuring system user 'appuser' exists..."
if ! id -u appuser >/dev/null 2>&1; then
  useradd --system --no-create-home --shell /usr/sbin/nologin appuser
  log "Created system user 'appuser'."
else
  log "System user 'appuser' already exists; skipping."
fi

log "Creating application, backup, log, and frontend directories..."
mkdir -p /opt/production-app /opt/production-app/backup
mkdir -p /var/log/production-app
mkdir -p /var/www/production-app /var/www/production-app-backup

chown -R appuser:appuser /opt/production-app /var/log/production-app
chmod 750 /opt/production-app /opt/production-app/backup /var/log/production-app

chown -R www-data:www-data /var/www/production-app /var/www/production-app-backup
chmod -R 755 /var/www/production-app /var/www/production-app-backup

if [[ -n "${RDS_SECRET_ARN:-}" && -n "${RDS_ENDPOINT:-}" ]]; then
  log "Writing non-secret RDS pointer configuration to /opt/production-app/rds.conf..."
  umask 077
  cat <<EOF > /opt/production-app/rds.conf
RDS_SECRET_ARN="${RDS_SECRET_ARN}"
RDS_ENDPOINT="${RDS_ENDPOINT}"
RDS_DB_NAME="${RDS_DB_NAME:-productiondb}"
EOF
  chmod 600 /opt/production-app/rds.conf
fi

log "Writing Nginx site configuration at /etc/nginx/sites-available/production-app..."
cat <<'EOF' > /etc/nginx/sites-available/production-app
server {
    listen 80 default_server;
    server_name _;

    root /var/www/production-app;
    index index.html;

    # ALB readiness health check proxied to Spring Boot Actuator
    location = /health/ready {
        proxy_pass http://127.0.0.1:8080/actuator/health/readiness;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }

    # React Single Page Application (SPA) routing
    location / {
        try_files $uri $uri/ /index.html;
    }

    # Reverse proxy /api/ requests to Spring Boot on localhost:8080 (preserving /api/ path)
    location /api/ {
        proxy_pass http://127.0.0.1:8080;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_set_header X-Forwarded-Host $host;
        proxy_set_header X-Forwarded-Port $server_port;
    }
}
EOF

log "Enabling production-app Nginx site and disabling default site..."
ln -sf /etc/nginx/sites-available/production-app /etc/nginx/sites-enabled/production-app
rm -f /etc/nginx/sites-enabled/default

log "Validating Nginx configuration..."
nginx -t

log "Reloading Nginx..."
systemctl reload nginx

log "Creating systemd service /etc/systemd/system/production-app.service..."
cat <<'EOF' > /etc/systemd/system/production-app.service
[Unit]
Description=Production Spring Boot Application
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=appuser
Group=appuser
WorkingDirectory=/opt/production-app
Environment=SERVER_PORT=8080
Environment=SPRING_PROFILES_ACTIVE=prod
EnvironmentFile=-/opt/production-app/.env
ExecStart=/usr/bin/java -jar /opt/production-app/application.jar
Restart=on-failure
RestartSec=10
StandardOutput=journal
StandardError=journal
SyslogIdentifier=production-app

[Install]
WantedBy=multi-user.target
EOF

log "Reloading systemd and enabling production-app.service at boot (not starting yet)..."
systemctl daemon-reload
systemctl enable production-app.service

if ! command -v aws >/dev/null 2>&1; then
  log "Installing AWS CLI v2..."
  curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
  unzip -q /tmp/awscliv2.zip -d /tmp
  /tmp/aws/install --update
  rm -rf /tmp/aws /tmp/awscliv2.zip
fi

log "Installing AWS CodeDeploy Agent for region ${AWS_REGION}..."
cd /tmp
wget -q "https://aws-codedeploy-${AWS_REGION}.s3.${AWS_REGION}.amazonaws.com/latest/install" -O /tmp/codedeploy-install
chmod +x /tmp/codedeploy-install
/tmp/codedeploy-install auto
rm -f /tmp/codedeploy-install

systemctl enable codedeploy-agent
systemctl start codedeploy-agent
systemctl is-active --quiet codedeploy-agent
log "CodeDeploy Agent is active and running."

log "Installing and configuring Amazon CloudWatch Agent..."
wget -q "https://amazoncloudwatch-agent-${AWS_REGION}.s3.${AWS_REGION}.amazonaws.com/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb" -O /tmp/amazon-cloudwatch-agent.deb
dpkg -i -E /tmp/amazon-cloudwatch-agent.deb
rm -f /tmp/amazon-cloudwatch-agent.deb

mkdir -p /opt/aws/amazon-cloudwatch-agent/etc
cat <<'EOF' > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json
{
  "agent": {
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/syslog",
            "log_group_name": "/production/ec2/system",
            "log_stream_name": "{instance_id}/syslog"
          },
          {
            "file_path": "/var/log/cloud-init-output.log",
            "log_group_name": "/production/ec2/system",
            "log_stream_name": "{instance_id}/cloud-init"
          },
          {
            "file_path": "/var/log/production-app/*.log",
            "log_group_name": "/production/app/spring-boot",
            "log_stream_name": "{instance_id}/application"
          },
          {
            "file_path": "/var/log/nginx/access.log",
            "log_group_name": "/production/nginx/access",
            "log_stream_name": "{instance_id}/access"
          },
          {
            "file_path": "/var/log/nginx/error.log",
            "log_group_name": "/production/nginx/error",
            "log_stream_name": "{instance_id}/error"
          },
          {
            "file_path": "/var/log/aws/codedeploy-agent/codedeploy-agent.log",
            "log_group_name": "/production/codedeploy/agent",
            "log_stream_name": "{instance_id}/codedeploy-agent"
          }
        ]
      }
    }
  }
}
EOF

/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json

log "Initial EC2 provisioning completed successfully."
