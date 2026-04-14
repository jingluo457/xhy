#!/bin/bash
source ./common.sh

# 添加每日2点定时备份
add_cron() {
    cron_cmd="0 2 * * * cd $(pwd) && ./backup.sh >> cron.log 2>&1"
    (crontab -l 2>/dev/null | grep -v -F "$cron_cmd"; echo "$cron_cmd") | crontab -
    INFO "已添加每日2点自动备份"
}

# 删除定时任务
del_cron() {
    (crontab -l 2>/dev/null | grep -v -F "backup.sh") | crontab -
    INFO "已删除定时备份任务"
}

# 查看定时任务
list_cron() {
    crontab -l | grep backup.sh
}

case $1 in
    add) add_cron ;;
    del) del_cron ;;
    list) list_cron ;;
    *) echo "用法：$0 add|del|list" ;;
esac
