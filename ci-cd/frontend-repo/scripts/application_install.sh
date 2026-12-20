#!/usr/bin/env bash
set -euo pipefail

WEB_ROOT="/var/www/production-app"
BACKUP_DIR="/var/www/production-app-backup"
STAGED_DIST="/tmp/codedeploy-frontend/dist"

log() {
  echo "[$(date -u '+%Y-%m-%dT%H:%M:%SZ')] [frontend:application_install] $*"
}

if [[ ! -f "${STAGED_DIST}/index.html" ]]; then
  log "ERROR: Built frontend index.html not found in ${STAGED_DIST}"
  exit 1
fi

log "Backing up current frontend release to ${BACKUP_DIR}..."
rm -rf "${BACKUP_DIR:?}/"*
if [[ -n "$(ls -A "${WEB_ROOT}" 2>/dev/null || true)" ]]; then
  cp -a "${WEB_ROOT}/." "${BACKUP_DIR}/"
fi

log "Synchronizing new Vite dist/ build to ${WEB_ROOT}..."
rm -rf "${WEB_ROOT:?}/"*
cp -a "${STAGED_DIST}/." "${WEB_ROOT}/"

chown -R www-data:www-data "${WEB_ROOT}"
find "${WEB_ROOT}" -type d -exec chmod 755 {} +
find "${WEB_ROOT}" -type f -exec chmod 644 {} +

rm -rf /tmp/codedeploy-frontend
log "Frontend files deployed successfully."
