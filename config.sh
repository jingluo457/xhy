#!/bin/bash
# 核心配置文件 所有参数统一管理

# 备份源目录（可修改）
SOURCE_DIRS=(
    "./test_data/small"
    "./test_data/middle"
    "./test_data/large"
)

# 备份存储目录
BACKUP_ROOT="./backup"
# 恢复输出目录
RESTORE_DIR="./restored"

# 压缩配置：gzip, bzip2, xz
COMPRESS_TYPE="gzip"
# 备份保留天数
RETENTION_DAYS=7
# 加密密码（可修改）
ENCRYPT_PASSWORD="backup123"
# 日志目录
LOG_DIR="./logs"

