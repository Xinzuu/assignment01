#!/usr/bin/env bash
set -euo pipefail

# ---------- Settings ----------
WARN_THRESHOLD=80
CRIT_THRESHOLD=90
LOG_FILE="/var/log/disk_monitor.log"
CLEAN_OLD_LOGS=false          # set to true to delete old logs when critical
LOG_DIR="/var/log"
LOG_AGE_DAYS=30

timestamp() { date '+%Y-%m-%d %H:%M:%S'; }

log() {
  echo "$(timestamp) $1" | tee -a "${LOG_FILE}"
}

clean_old_logs() {
  log "Cleaning logs older than ${LOG_AGE_DAYS} days in ${LOG_DIR}"
  find "${LOG_DIR}" -type f -name "*.gz" -mtime +"${LOG_AGE_DAYS}" -delete 2>/dev/null || true
}

check_disk() {
  # Skip header, tmpfs, and other virtual filesystems
  df -P -x tmpfs -x devtmpfs -x squashfs | awk 'NR>1 {gsub(/%/,"",$5); print $5, $6}' |
  while read -r usage mount; do
    if [ "${usage}" -ge "${CRIT_THRESHOLD}" ]; then
      log "CRITICAL: ${mount} is ${usage}% full"
      if [ "${CLEAN_OLD_LOGS}" = true ] && [ "${mount}" = "/" ]; then
        clean_old_logs
      fi
    elif [ "${usage}" -ge "${WARN_THRESHOLD}" ]; then
      log "WARNING: ${mount} is ${usage}% full"
    else
      log "OK: ${mount} is ${usage}% full"
    fi
  done
}

log "--- Disk check started ---"
check_disk
log "--- Disk check finished ---"
