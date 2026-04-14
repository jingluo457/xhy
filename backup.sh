#!/bin/bash
source ./common.sh
source ./incremental.sh
source ./alert.sh

# 主备份函数
main_backup() {
    check_disk "$BACKUP_ROOT"
    mkdir -p "$BACKUP_ROOT"
    local time_mark=$(date +%Y%m%d_%H%M%S)
    local total_success=0

    INFO "========== 开始备份任务 =========="
    log "备份任务启动"

    # 遍历备份目录
    for src in "${SOURCE_DIRS[@]}"; do
        [ -d "$src" ] || { WARN "目录不存在：$src"; continue; }

        local name=$(basename "$src")
        # 修正：用$BACKUP_ROOT变量，避免硬编码绝对路径
        local dest="${BACKUP_ROOT}/${name}_${time_mark}.tar.${COMPRESS_TYPE}"

        # 执行增量备份
        do_incremental "$src" "$dest"

        # 修正：gpg加密前检查文件是否存在
        if [ -f "$dest" ]; then
            # 加密备份文件
            gpg --batch --passphrase "$ENCRYPT_PASSWORD" -c "$dest"
            # 加密成功后删除原文件
            rm -f "$dest"
            log "已加密：$dest.gpg"
            total_success=$((total_success+1))
        else
            ERROR "备份文件生成失败：$dest，跳过加密"
            log "备份文件生成失败：$dest"
        fi
    done

    # 自动清理旧备份
    find "$BACKUP_ROOT" -mtime +$RETENTION_DAYS -delete
    INFO "已清理 ${RETENTION_DAYS} 天前的旧备份"

    if [ $total_success -gt 0 ]; then
        alert_success
        INFO "备份全部完成！成功数：$total_success"
    else
        alert_fail
        ERROR "备份失败，无成功备份"
        exit 1
    fi
}

main_backup
