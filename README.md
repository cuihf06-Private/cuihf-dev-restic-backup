# Restic 自动化备份与实时挂载系统 (cuihf_Dev 项目)

本项目为 `/data1/cuihf_Dev` 目录提供基于 Restic 的增量备份方案，并可结合 Systemd 实现备份数据的全机只读共享挂载。

## 1. 系统架构 (System Architecture)

*   **源路径 (Source):** `/data1/cuihf_Dev`
*   **备份仓库 (Repository):** `/data2/BackupAgainstAIYOLO/cuihf_Dev/restic-repo`
*   **挂载点 (Mount Point):** `/data1/Backup/restic_cuihf_Dev`
*   **运行用户:** `cuihfbackup`
*   **备份频率:** 每小时一次 (Cron 驱动)
*   **持久化挂载:** 开机自启，挂载点对全机用户只读共享 (Systemd 驱动，使用 `--no-lock` 避免阻塞定时备份清理)

## 2. 文件清单 (File List)

| 文件名 | 用途 | 权限 |
| :--- | :--- | :--- |
| `restic` | Restic 二进制可执行文件 | 755 |
| `.restic_password` | 备份仓库加密密码 (严禁泄露) | 600 |
| `restic-backup.sh` | 核心备份脚本 (处理初始化、备份、清理策略) | 755 |
| `restic-excludes.txt` | 权限不可读文件排除清单 | 644 |
| `restic-mount.sh` | 自动挂载脚本 (处理环境检测、残留清理、共享挂载) | 755 |
| `restic-mount-cuihf-dev.service` | Systemd 服务配置文件 (用于注册系统级自启) | 644 |
| `backup.log` | 实时备份日志 | 644 |
| `RESTORE_CHEAT_SHEET.md` | 数据恢复快速参考手册 | 644 |

## 3. 自动化任务说明

### 3.1 备份策略 (Retention Policy)
备份脚本会自动执行 `restic forget` 进行过期快照清理，保留规则如下：
*   **24 Hourly:** 保留过去 24 小时的每小时快照
*   **7 Daily:** 保留过去 7 天的每日快照
*   **4 Weekly:** 保留过去 4 周的每周快照
*   **6 Monthly:** 保留过去 6 个月的每月快照
*   **2 Yearly:** 保留过去 2 年的每年快照

### 3.2 定时任务 (Cron)
已配置在 `cuihfbackup` 用户的 crontab 中：
```text
0 * * * * /data2/BackupAgainstAIYOLO/cuihf_Dev/restic-backup.sh
```

### 3.3 已知排除项
当前运行用户无法读取以下文件，因此备份脚本通过 `restic-excludes.txt` 显式排除：
```text
/data1/cuihf_Dev/DEV/LUOYI/data/models/mineru/modelscope/models/OpenDataLab/PDF-Extract-Kit-1___0/.msc
```
如需完整备份该文件，请管理员调整源文件权限后，从 `restic-excludes.txt` 移除此项并重新执行备份。

## 4. 管理员配置步骤 (Root/Sudo Required)

为了实现**开机自启**和**全机用户可见**，请管理员执行以下操作：

1.  **创建挂载点:**
    ```bash
    sudo mkdir -p /data1/Backup/restic_cuihf_Dev
    sudo chown cuihfbackup:cuihfbackup /data1/Backup/restic_cuihf_Dev
    ```
2.  **开启 FUSE 共享权限:**
    ```bash
    sudo sed -i 's/#user_allow_other/user_allow_other/g' /etc/fuse.conf
    ```
3.  **注册并启动服务:**
    ```bash
    sudo cp /data2/BackupAgainstAIYOLO/cuihf_Dev/restic-mount-cuihf-dev.service /etc/systemd/system/
    sudo systemctl daemon-reload
    sudo systemctl enable restic-mount-cuihf-dev.service
    sudo systemctl start restic-mount-cuihf-dev.service
    ```

## 5. 如何访问备份数据

所有用户均可通过以下路径浏览历史备份：
`cd /data1/Backup/restic_cuihf_Dev/snapshots/latest`

*   该目录为**只读**挂载，任何用户无法修改或删除其中的内容。
*   `latest` 始终指向最近一次完成的备份。
*   新的备份完成后，挂载点内容会自动更新，无需重启服务。

## 6. 常见维护命令

*   **查看服务状态:** `systemctl status restic-mount-cuihf-dev.service`
*   **查看备份日志:** `tail -f /data2/BackupAgainstAIYOLO/cuihf_Dev/backup.log`
*   **手动触发备份:** `/data2/BackupAgainstAIYOLO/cuihf_Dev/restic-backup.sh`
*   **手动执行挂载 (本用户):**
    ```bash
    /data2/BackupAgainstAIYOLO/cuihf_Dev/restic -r /data2/BackupAgainstAIYOLO/cuihf_Dev/restic-repo --password-file /data2/BackupAgainstAIYOLO/cuihf_Dev/.restic_password mount /data1/Backup/restic_cuihf_Dev --allow-other --no-lock
    ```
*   **手动卸载:** `fusermount -u /data1/Backup/restic_cuihf_Dev`

---
*注：本项目参照 `/data2/BackupAgainstAIYOLO/cuihf/README.md` 创建。*
