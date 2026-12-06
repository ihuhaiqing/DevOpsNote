#!/bin/bash

# 遇到错误立即退出，并启用管道失败检测
set -euo pipefail

# 获取昨天的日期，用作日志目录名和归档名
name=$(date -d '-1 day' '+%Y-%m-%d')
# 每个应用目录保留最近的归档数量
retain=14

# 需要处理的应用日志目录
app_dirs=(
    /usr/local/baipao/manager/applog
    /usr/local/baipao/driverapp/applog
    /usr/local/baipao/schedule/applog
)

for log_dir in "${app_dirs[@]}"; do
    if [[ ! -d "$log_dir/$name" ]]; then
        printf '跳过：日志目录不存在：%s\n' "$log_dir/$name" >&2
        continue
    fi

    tar -czf "$log_dir/$name.tar.gz" -C "$log_dir" --remove-files "$name"

    # 保留最近的 retain 个归档，删除更旧的归档
    mapfile -t old_archives < <(
        find "$log_dir" -maxdepth 1 -type f -name '*.tar.gz' -printf '%T@ %p\n' \
            | sort -rn \
            | tail -n +$((retain + 1)) \
            | cut -d ' ' -f 2-
    )

    if ((${#old_archives[@]})); then
        rm -f -- "${old_archives[@]}"
    fi
done
