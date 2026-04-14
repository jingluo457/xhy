#!/bin/bash
source ./common.sh

# 恢复前校验
do_restore() {
    local file=$1
    local restore_path=$2

    # 校验文件
    check_single ${file%.gpg}
    [ -f $file ] || { ERROR "文件不存在"; exit 1; }

    # 安全确认
    read -p "确定要恢复吗？(y/n): " confirm
    [ "$confirm" != "y" ] && exit 0

    # 解密
    gpg --batch --passphrase $ENCRYPT_PASSWORD -d $file > ${file%.gpg}

    # 恢复
    mkdir -p $restore_path
    tar -xf ${file%.gpg} -C $restore_path
    INFO "恢复完成：$restore_path"
    log "恢复成功：$file"
}

# 列出备份
list_backups() {
    echo "======== 可用备份 ========"
    ls -lh $BACKUP_ROOT/*.gpg
}

if [ $# -ne 2 ]; then
    echo "用法：$0 备份文件 恢复目录"
    list_backups
    exit 1
fi

do_restore $1 $2
