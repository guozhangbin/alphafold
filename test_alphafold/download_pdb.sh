#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "PDB 数据库下载脚本 - 国内加速版"
echo "当前时间: $(date)"
echo "=========================================="

# 配置下载目录
PDB_DIR="$HOME/pdb_data"
mkdir -p "$PDB_DIR"

# 检查是否安装了 aria2
if ! command -v aria2c &> /dev/null; then
    echo "检测到未安装 aria2，正在安装..."
    sudo apt-get update
    sudo apt-get install -y aria2
    echo "aria2 安装完成！"
fi

# 配置国内加速代理
PROXY="https://gh-proxy.com/"

# PDB 数据库下载地址
PDB_URLS=(
    "https://files.rcsb.org/pub/pdb/data/structures/all/pdb/pdb.tar.gz"
    "https://ftp.ebi.ac.uk/pub/databases/pdb/data/structures/all/pdb/pdb.tar.gz"
    "https://pdbj.org/mirror/files/pdb/data/structures/all/pdb/pdb.tar.gz"
)

# 下载 PDB 数据
download_pdb_data() {
    echo "开始下载 PDB 数据库..."
    cd "$PDB_DIR"
    
    # 下载 PDB 结构数据
    echo "下载 PDB 结构数据..."
    
    # 尝试所有下载链接
    download_success=false
    for pdb_url in "${PDB_URLS[@]}"; do
        echo "正在尝试下载从 $pdb_url..."
        
        # 直接下载
        aria2c -x 16 -s 16 -k 1M --async-dns=false -o "pdb_data.tar.gz" "$pdb_url" && {
            # 解压 PDB 数据
            echo "正在解压 PDB 数据..."
            tar -xf "pdb_data.tar.gz"
            rm "pdb_data.tar.gz"
            download_success=true
            break
        }
        
        # 尝试使用代理
        echo "直接下载失败，尝试使用代理..."
        aria2c -x 16 -s 16 -k 1M --async-dns=false -o "pdb_data.tar.gz" "${PROXY}${pdb_url}" && {
            # 解压 PDB 数据
            echo "正在解压 PDB 数据..."
            tar -xf "pdb_data.tar.gz"
            rm "pdb_data.tar.gz"
            download_success=true
            break
        }
        
        # 尝试使用其他代理
        echo "代理下载也失败，尝试使用其他代理..."
        alt_proxy="https://hub.fastgit.org/"
        aria2c -x 16 -s 16 -k 1M --async-dns=false -o "pdb_data.tar.gz" "${alt_proxy}${pdb_url}" && {
            # 解压 PDB 数据
            echo "正在解压 PDB 数据..."
            tar -xf "pdb_data.tar.gz"
            rm "pdb_data.tar.gz"
            download_success=true
            break
        }
    done
    
    if [ "$download_success" = false ]; then
        echo "所有下载方式都失败，请手动下载 PDB 数据"
        echo "PDB 数据库下载链接:"
        for pdb_url in "${PDB_URLS[@]}"; do
            echo "- $pdb_url"
        done
        echo "下载完成后请解压到 $PDB_DIR 目录"
        return 1
    fi
    
    echo "PDB 数据库下载完成！"
    cd - > /dev/null
}

# 主逻辑
download_pdb_data

echo ""
echo "=========================================="
echo "PDB 数据库下载完成！"
echo "PDB 数据目录: $PDB_DIR"
echo ""
echo "使用方法:"
echo "1. 运行 AlphaFold 时，设置 --data_dir 包含 PDB 数据目录"
echo "2. 例如: --data_dir=$PDB_DIR"
echo "=========================================="
