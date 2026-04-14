#!/bin/bash
source ./config.sh
source ./common.sh

# 钉钉告警
send_ding() {
    local title=$1
    local content=$2
    curl -s -X POST $DING_WEBHOOK \
        -H "Content-Type: application/json" \
        -d '{"msgtype":"text","text":{"content":"'$title'\n'$content'"}}'
}

# 备份失败告警
alert_fail() {
    local msg="备份任务失败！时间：$(date)"
    log $msg
    send_ding "备份失败" "$msg"
}

# 备份成功告警
alert_success() {
    local msg="备份任务完成！时间：$(date)"
    log $msg
}
