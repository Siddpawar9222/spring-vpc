#!/usr/bin/env bash
set -euo pipefail

WEB_ROOT="/var/www/production-app"
BACKUP_DIR="/var/www/production-app-backup"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [frontend:validate_service] $*"
}

restore_previous_frontend() {
  if [[ -f "${BACKUP_DIR}/index.html" ]]; then
    log "Validation failed; restoring previous frontend release from ${BACKUP_DIR}..."
    rm -rf "${WEB_ROOT:?}/"*
    cp -a "${BACKUP_DIR}/." "${WEB_ROOT}/"
    chown -R www-data:www-data "${WEB_ROOT}"
    systemctl reload nginx || true
    log "Previous frontend release restored."
  else
    log "No previous frontend backup found at ${BACKUP_DIR}."
  fi
}

log "Validating Nginx configuration..."
if ! nginx -t; then
  log "ERROR: nginx -t failed."
  restore_previous_frontend
  exit 1
fi

log "Reloading Nginx..."
systemctl reload nginx

HTTP_CODE="$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1/ || echo "000")"
if [[ "${HTTP_CODE}" != "200" ]]; then
  log "ERROR: Frontend returned HTTP ${HTTP_CODE} instead of 200."
  restore_previous_frontend
  exit 1
fi

log "Frontend validation passed (HTTP ${HTTP_CODE})."
