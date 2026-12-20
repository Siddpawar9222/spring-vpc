#!/usr/bin/env bash
set -euo pipefail

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [user-data] $*"
}

log "Starting initial EC2 provisioning for production-app..."

export DEBIAN_FRONTEND=noninteractive

log "Updating apt package indexes..."
apt-get update -y

log "Installing OpenJDK 21 and Nginx..."
apt-get install -y openjdk-21-jdk-headless nginx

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

log "Creating application, log, and frontend directories..."
mkdir -p /opt/production-app
mkdir -p /var/log/production-app
mkdir -p /var/www/production-app

chown -R appuser:appuser /opt/production-app /var/log/production-app
chmod 750 /opt/production-app /var/log/production-app

chown -R www-data:www-data /var/www/production-app
chmod -R 755 /var/www/production-app

log "Writing Nginx site configuration at /etc/nginx/sites-available/production-app..."
cat <<'EOF' > /etc/nginx/sites-available/production-app
server {
    listen 80 default_server;
    server_name _;

    root /var/www/production-app;
    index index.html;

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

log "Initial EC2 provisioning completed successfully."




# ==============================================================================
# EC2 INITIAL SERVER PROVISIONING (USER DATA)
#
# This script runs automatically as root when the EC2 instance boots for the
# first time. It prepares the EC2 server to host our React + Spring Boot
# application without manually configuring the instance.
#
# What this script does:
#
# 1. Updates the Ubuntu package indexes and installs OpenJDK 21 and Nginx.
#
# 2. Enables and starts Nginx so it runs automatically whenever the EC2
#    instance starts.
#
# 3. Creates a dedicated Linux system user named 'appuser' to run the
#    Spring Boot application instead of running it as root.
#
# 4. Creates the required application directories:
#      /opt/production-app       -> Stores the Spring Boot JAR.
#      /var/log/production-app   -> Stores application logs.
#      /var/www/production-app   -> Stores the React production build.
#
# 5. Assigns appropriate ownership and permissions to these directories so
#    the application user and Nginx can access only what they need.
#
# 6. Configures Nginx as the web server and reverse proxy:
#      - Serves the React frontend from /var/www/production-app.
#      - Supports React client-side routing using index.html fallback.
#      - Forwards /api/ requests to Spring Boot running on localhost:8080.
#      - Preserves the original API request path and forwards request headers.
#
# 7. Enables the production-app Nginx site, removes the default Nginx site,
#    validates the configuration, and reloads Nginx.
#
# 8. Creates a systemd service named 'production-app.service' to manage the
#    Spring Boot application:
#      - Runs the JAR using Java 21 as the dedicated appuser.
#      - Uses port 8080.
#      - Automatically restarts the application if it fails.
#      - Sends application output to the systemd journal.
#
# 9. Reloads systemd and enables the Spring Boot service at boot.
#    The service is intentionally not started because the application JAR
#    will be deployed later through our CI/CD pipeline.
#
# Expected result:
# The EC2 instance is fully prepared to host the application. Nginx is running,
# Java is installed, and the Spring Boot systemd service is ready. The CI/CD
# pipeline will deploy the React build and Spring Boot JAR separately.
# ==============================================================================