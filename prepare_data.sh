#!/bin/bash
# 生成测试数据
rm -rf test_data
mkdir -p test_data/{small,middle,large}

# 小文件 5MB
dd if=/dev/zero of=test_data/small/file1.txt bs=1M count=5
# 中文件 50MB
dd if=/dev/zero of=test_data/middle/file2.jpg bs=1M count=50
# 大文件 200MB
dd if=/dev/zero of=test_data/large/file3.db bs=1M count=200

echo "测试数据生成完成！"
du -sh test_data/*
