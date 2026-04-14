#!/bin/bash
# 公共工具函数 所有脚本共用
source ./config.sh

# 颜色输出
INFO()  { echo -e "\033[32m[INFO] $1\033[0m"; }
WARN()  { echo -e "\033[33m[WARN] $1\033[0m"; }
ERROR() { echo -e "\033[31m[ERROR] $1\033[0m"; }

# 日志记录
LOG_FILE="${LOG_DIR}/backup_$(date +%Y%m%d).log"
log() {
    mkdir -p $LOG_DIR
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> $LOG_FILE
    echo "$1"
}

# 校验文件完整性
check_md5() {
    local file=$1
    local md5_file="${file}.md5"
    [ -f $md5_file ] || return 1
    md5sum -c $md5_file >/dev/null 2>&1
    return $?
}

# 磁盘空间检查
check_disk() {
    local path=$1
    local free=$(df -P $path | awk 'NR==2 {print $4}')
    if [ $free -lt 1048576 ]; then
        ERROR "磁盘空间不足！"
        log "磁盘空间不足，终止操作"
        exit 1
    fi
}
