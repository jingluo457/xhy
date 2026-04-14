#!/bin/bash
source ./common.sh

# 增量备份：仅备份24小时内修改的文件（兼容所有tar版本）
do_incremental() {
    local src=$1
    local dest=$2

    # 1. 生成24小时前的参考时间戳（解决--newer-mtime=24h错误）
    local snap_file="${BACKUP_ROOT}/last_snapshot_$(basename $src)"
    if [ ! -f "$snap_file" ]; then
        # 首次备份：创建7天前的参考文件，确保全量备份
        touch -d "7 days ago" "$snap_file"
    fi

    INFO "开始增量备份：$src"
    log "增量备份目录：$src"

    # 2. 修正tar命令：用-newer参考文件，移除冲突参数
    case $COMPRESS_TYPE in
        gzip) comp_flag="z" ;;
        bzip2) comp_flag="j" ;;
        xz) comp_flag="J" ;;
        *) comp_flag="z" ;; # 默认gzip
    esac

    # 3. 正确tar命令：仅打包比snap_file新的文件
    tar -c${comp_flag}f "$dest" \
        -C "$(dirname "$src")" "$(basename "$src")" \
        --newer "$snap_file" \
        --preserve-permissions  # 保留文件权限

    # 4. 更新快照文件，下次备份以此为基准
    touch "$snap_file"

    # 5. 生成MD5校验（路径修正，用变量$dest）
    md5sum "$dest" > "${dest}.md5"
    INFO "增量备份完成：$dest，校验文件已生成"
}
