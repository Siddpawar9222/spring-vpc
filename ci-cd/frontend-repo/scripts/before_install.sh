#!/usr/bin/env bash
set -euo pipefail

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [frontend:before_install] $*"
}

log "Ensuring frontend target and backup directories exist..."
mkdir -p /var/www/production-app /var/www/production-app-backup
chown -R www-data:www-data /var/www/production-app /var/www/production-app-backup
chmod -R 755 /var/www/production-app /var/www/production-app-backup

log "Cleaning staging directory /tmp/codedeploy-frontend..."
rm -rf /tmp/codedeploy-frontend
mkdir -p /tmp/codedeploy-frontend

log "BeforeInstall completed."
