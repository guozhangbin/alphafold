#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 2 工具安装脚本"
echo "当前时间: $(date)"
echo "=========================================="

# 检查 Conda 环境
if [ -d "$HOME/miniconda3" ]; then
    source "$HOME/miniconda3/bin/activate" af2
    echo "✓ 激活 AlphaFold 2 Conda 环境"
elif [ -d "$HOME/anaconda3" ]; then
    source "$HOME/anaconda3/bin/activate" af2
    echo "✓ 激活 AlphaFold 2 Conda 环境"
else
    echo "错误: 未找到 Conda 环境！"
    exit 1
fi

# 使用 Conda 安装工具
echo "\n使用 Conda 安装 AlphaFold 2 工具..."

# 安装 HMMER 工具
echo "安装 HMMER 工具..."
conda install -y -c bioconda hmmer

# 安装 HH-suite 工具
echo "安装 HH-suite 工具..."
conda install -y -c bioconda hhsuite

# 安装 kalign
echo "安装 kalign..."
conda install -y -c bioconda kalign2 || {
    echo "kalign2 安装失败，尝试使用 pip 安装..."
    pip install kalign2
}

# 验证安装
echo "\n验证工具安装..."
tools=("jackhmmer" "hhblits" "hhsearch" "hmmsearch" "hmmbuild" "kalign")
all_installed=true

for tool in "${tools[@]}"; do
    if command -v $tool &> /dev/null; then
        echo "✓ $tool 已安装"
    else
        echo "✗ $tool 未安装"
        all_installed=false
    fi
done

# 退出 Conda 环境
conda deactivate

# 显示安装结果
echo "\n=========================================="
if [ "$all_installed" = true ]; then
    echo "所有工具安装成功！"
else
    echo "部分工具安装失败，请检查错误信息"
fi
echo "=========================================="

echo "AlphaFold 2 工具安装完成！"
