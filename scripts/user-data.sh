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
