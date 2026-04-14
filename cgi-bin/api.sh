#!/bin/bash
# Web 接口：给前端提供数据（毕业设计专用）
# 必须放在第一行，无空格、无多余字符

source ./common.sh

# 兼容命令行测试和CGI两种场景
if [ $# -ge 1 ]; then
    type="$1"
    if [ "$type" = "restore" ] && [ $# -ge 2 ]; then
        file="$2"
    fi
else
    type=$(echo "$QUERY_STRING" | grep -oP 'type=\K[^&]+')
    file=$(echo "$QUERY_STRING" | grep -oP 'file=\K[^&]+')
fi

# 必须输出CGI响应头
echo "Content-Type: text/plain"
echo ""

case $type in
    status)
        count=$(ls "$BACKUP_ROOT"/*.gpg 2>/dev/null | wc -l)
        last_file=$(ls -t "$BACKUP_ROOT"/*.gpg 2>/dev/null | head -1)
        last=${last_file:+$(echo "$last_file" | grep -oP '\d{8}_\d{6}' | head -1)}
        last=${last:-"无"}
        size=$(du -sh "$BACKUP_ROOT" 2>/dev/null | awk '{print $1}')
        size=${size:-"0B"}
        echo "$count|$last|$size"
        ;;
    list)
        ls -lh "$BACKUP_ROOT"/*.gpg 2>/dev/null | awk '{print $9"|"$5"|"$6" "$7}' | sed 's/\.gpg//'
        ;;
    log)
        if [ -d "$LOG_DIR" ]; then
            cat "$LOG_DIR"/*.log 2>/dev/null | tail -30
        else
            cat "$LOG_DIR" 2>/dev/null | tail -30
        fi
        ;;
    backup)
        ./backup.sh
        echo "备份执行完成"
        ;;
    restore)
        ./restore.sh "$BACKUP_ROOT/$file.gpg" "./restored"
        echo "恢复完成"
        ;;
    *)
        echo "error"
        ;;
esac
