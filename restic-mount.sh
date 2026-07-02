#!/bin/bash

# 环境变量配置
export RESTIC_REPOSITORY="/data2/BackupAgainstAIYOLO/cuihf_Dev/restic-repo"
export RESTIC_PASSWORD_FILE="/data2/BackupAgainstAIYOLO/cuihf_Dev/.restic_password"
RESTIC_BIN="/data2/BackupAgainstAIYOLO/cuihf_Dev/restic"
MOUNT_POINT="/data1/Backup/restic_cuihf_Dev"

echo "Checking Restic repository status..."

# 1. 检查仓库是否已经初始化
while [ ! -f "${RESTIC_REPOSITORY}/config" ]; do
    echo "[$(date)] Repository not initialized yet. Waiting 60 seconds..."
    sleep 60
done

# 2. 在挂载前，先尝试卸载以清理可能的残留死挂载点
echo "[$(date)] Ensuring mount point is clean..."
/usr/bin/fusermount -u "${MOUNT_POINT}" 2>/dev/null || true

# 3. 执行挂载
echo "[$(date)] Starting restic mount at ${MOUNT_POINT}..."
exec "${RESTIC_BIN}" mount "${MOUNT_POINT}" --allow-other --no-lock
