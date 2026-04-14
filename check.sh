#!/bin/bash
source ./common.sh

# 校验所有备份
check_all() {
    INFO "开始校验所有备份文件完整性"
    for file in $(find $BACKUP_ROOT -name "*.$COMPRESS_TYPE"); do
        if check_md5 $file; then
            log "校验成功：$file"
        else
            ERROR "校验失败：$file"
            log "备份文件损坏：$file"
        fi
    done
}

# 单个文件校验
check_single() {
    local file=$1
    if check_md5 $file; then
        INFO "校验通过：$file"
    else
        ERROR "校验失败：$file"
        exit 1
    fi
}

if [ $# -eq 0 ]; then
    check_all
else
    check_single $1
fi
