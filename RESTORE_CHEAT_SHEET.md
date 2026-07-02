# Restic 恢复操作指南 (cuihf_Dev)

本文档提供了使用 Restic 恢复 `/data1/cuihf_Dev` 备份数据的常用命令。

## 0. 环境变量准备
```bash
export BASE_DIR="/data2/BackupAgainstAIYOLO/cuihf_Dev"
export RESTIC_REPOSITORY="${BASE_DIR}/restic-repo"
export RESTIC_PASSWORD_FILE="${BASE_DIR}/.restic_password"
RESTIC_BIN="${BASE_DIR}/restic"
```

## 1. 查看历史快照
```bash
$RESTIC_BIN snapshots
```

## 2. 恢复整个快照
```bash
$RESTIC_BIN restore latest --target /tmp/restore-cuihf-dev
```

## 3. 恢复单个文件或目录
```bash
$RESTIC_BIN restore latest --target /tmp/restore-single --include /data1/cuihf_Dev/DEV/example
```

## 4. 浏览快照内容
```bash
$RESTIC_BIN ls latest
```

或者使用 `mount` 将备份挂载为本地文件系统（需安装 fuse）：
```bash
mkdir -p /tmp/restic-cuihf-dev
$RESTIC_BIN mount /tmp/restic-cuihf-dev
```

## 5. 检查仓库完整性
```bash
$RESTIC_BIN check
```

---
**提示:** 所有日志信息都记录在 `${BASE_DIR}/backup.log` 中。
