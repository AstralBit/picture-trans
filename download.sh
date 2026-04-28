#!/usr/bin/env bash
#
# 批量下载图片脚本
# 用法:
#   1. 将图片 URL 逐行写入 urls.txt
#   2. 运行: ./download.sh
#   或直接传入单个 URL:
#      ./download.sh "https://cdn.qisemiyun.com/..."

set -euo pipefail

OUTPUT_DIR="."
URL_FILE="urls.txt"

mkdir -p "$OUTPUT_DIR"

download() {
    local url="$1"
    # 去掉 ? 后面的参数，再取最后一段作为文件名
    local filename
    filename=$(echo "$url" | sed 's/?.*//' | awk -F'/' '{print $NF}')

    if [[ -z "$filename" ]]; then
        filename="image_$(date +%s%N).png"
    fi

    local output_path="$OUTPUT_DIR/$filename"

    if [[ -f "$output_path" ]]; then
        echo "⏭  已存在，跳过: $filename"
        return
    fi

    # 去掉查询参数，下载原图
    local clean_url="${url%%\?*}"

    echo "⬇  下载: $filename"
    curl -sL -o "$output_path" "$clean_url"
    echo "✅ 完成: $output_path"
}

# 如果有命令行参数，直接下载
if [[ $# -gt 0 ]]; then
    for url in "$@"; do
        download "$url"
    done
    exit 0
fi

# 否则从 urls.txt 逐行读取
if [[ ! -f "$URL_FILE" ]]; then
    echo "请创建 $URL_FILE 文件，每行一个图片 URL"
    exit 1
fi

while IFS= read -r url || [[ -n "$url" ]]; do
    # 跳过空行和注释
    [[ -z "$url" || "$url" == \#* ]] && continue
    download "$url"
done < "$URL_FILE"

echo ""
echo "全部完成！文件保存在 $OUTPUT_DIR/"
