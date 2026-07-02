#!/bin/bash

# Configuration
BASE_DIR="/data2/BackupAgainstAIYOLO/cuihf_Dev"
RESTIC_BIN="${BASE_DIR}/restic"
RESTIC_REPOSITORY="${BASE_DIR}/restic-repo"
RESTIC_PASSWORD_FILE="${BASE_DIR}/.restic_password"
SOURCE_DIR="/data1/cuihf_Dev"
LOG_FILE="${BASE_DIR}/backup.log"
LOCK_FILE="${BASE_DIR}/.backup_lock"
EXCLUDE_FILE="${BASE_DIR}/restic-excludes.txt"

# 0. Check for lock file to prevent overlapping runs
if [ -f "${LOCK_FILE}" ]; then
    OLD_PID=$(cat "${LOCK_FILE}")
    if kill -0 "${OLD_PID}" 2>/dev/null; then
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: Another backup process (PID ${OLD_PID}) is still running. Exiting." >> "${LOG_FILE}"
        exit 0
    else
        echo "[$(date '+%Y-%m-%d %H:%M:%S')] WARNING: Found stale lock file for PID ${OLD_PID}. Cleaning up." >> "${LOG_FILE}"
    fi
fi
echo $$ > "${LOCK_FILE}"

cleanup() {
    rm -f "${LOCK_FILE}"
}
trap cleanup EXIT

# Export variables for restic
export RESTIC_REPOSITORY
export RESTIC_PASSWORD_FILE

# Ensure log file exists
touch "${LOG_FILE}"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "${LOG_FILE}"
}

log "Backup process started."

# 1. Check if restic is present
if [ ! -f "${RESTIC_BIN}" ]; then
    log "ERROR: restic binary not found at ${RESTIC_BIN}"
    exit 1
fi

# 2. Check if source directory exists
if [ ! -d "${SOURCE_DIR}" ]; then
    log "ERROR: source directory not found at ${SOURCE_DIR}"
    exit 1
fi

# 3. Initialize repository if it doesn't exist
if ! "${RESTIC_BIN}" snapshots >/dev/null 2>&1; then
    log "Initializing restic repository..."
    if "${RESTIC_BIN}" init >> "${LOG_FILE}" 2>&1; then
        log "Repository initialized successfully."
    else
        log "ERROR: Failed to initialize repository."
        exit 1
    fi
fi

# 4. Perform backup
log "Starting backup of ${SOURCE_DIR}..."
if "${RESTIC_BIN}" backup "${SOURCE_DIR}" --exclude-file "${EXCLUDE_FILE}" >> "${LOG_FILE}" 2>&1; then
    log "Backup completed successfully."
else
    log "ERROR: Backup failed."
    exit 1
fi

# 5. Maintenance (Forget and Prune)
log "Cleaning up old snapshots..."
if "${RESTIC_BIN}" forget \
    --keep-hourly 24 \
    --keep-daily 7 \
    --keep-weekly 4 \
    --keep-monthly 6 \
    --keep-yearly 2 \
    --prune >> "${LOG_FILE}" 2>&1; then
    log "Cleanup and prune completed successfully."
else
    log "ERROR: Cleanup/Prune failed."
    exit 1
fi

log "Backup process finished."
