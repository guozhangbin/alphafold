#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 3 PoseBusters 基准测试脚本"
echo "当前时间: $(date)"
echo "=========================================="

# 检查是否安装了 posebusters
if ! command -v bust &> /dev/null; then
    echo "检测到未安装 posebusters，正在安装..."
    pip install posebusters
    echo "posebusters 安装完成！"
fi

# 检查 AlphaFold 3 目录是否存在
if [ ! -d "../alphafold3" ]; then
    echo "错误: AlphaFold 3 目录不存在！"
    echo "请先运行 alphafold.sh 安装 AlphaFold 3"
    exit 1
fi

# 创建测试目录
TEST_DIR="$HOME/alphafold3_test"
mkdir -p "$TEST_DIR"

# 下载测试数据
download_test_data() {
    echo "下载测试数据..."
    cd "$TEST_DIR"
    
    # 下载示例蛋白质-配体复合物数据
    wget -c https://files.rcsb.org/view/1AKI.pdb -O protein.pdb || {
        echo "下载蛋白质结构失败，尝试使用代理..."
        wget -c https://gh-proxy.com/https://files.rcsb.org/view/1AKI.pdb -O protein.pdb
    }
    
    # 下载配体结构
    wget -c https://files.rcsb.org/view/1AKI_ligand.sdf -O ligand_true.sdf || {
        echo "下载配体结构失败，尝试使用代理..."
        wget -c https://gh-proxy.com/https://files.rcsb.org/view/1AKI_ligand.sdf -O ligand_true.sdf
    }
    
    echo "测试数据下载完成！"
    cd - > /dev/null
}

# 运行 AlphaFold 3 预测
af3_predict() {
    echo "运行 AlphaFold 3 预测..."
    cd "../alphafold3"
    
    # 激活 AlphaFold 3 环境
    if [ -d "$HOME/miniconda3" ]; then
        source "$HOME/miniconda3/bin/activate" af3
    elif [ -d "$HOME/anaconda3" ]; then
        source "$HOME/anaconda3/bin/activate" af3
    else
        echo "错误: 未找到 Conda 环境！"
        return 1
    fi
    
    # 运行 AlphaFold 3 预测
    # 注意：这里需要根据 AlphaFold 3 的实际命令行接口进行调整
    # 以下命令为示例，实际使用时需要修改
    python predict.py --protein_sequence "$(grep -A 1 "^ATOM" "$TEST_DIR/protein.pdb" | head -n 100 | tr -d '\n')" \
                     --ligand_smiles "CC(=O)Nc1ccc(O)c(OC)c1" \
                     --output_dir "$TEST_DIR"
    
    echo "AlphaFold 3 预测完成！"
    cd - > /dev/null
}

# 运行 PoseBusters 测试
run_posebusters() {
    echo "运行 PoseBusters 测试..."
    cd "$TEST_DIR"
    
    # 检查是否存在预测结果
    if [ ! -f "predicted_ligand.sdf" ]; then
        echo "错误: 未找到预测结果文件 predicted_ligand.sdf！"
        echo "请确保 AlphaFold 3 预测成功生成了配体结构文件"
        return 1
    fi
    
    # 运行 PoseBusters 测试
    echo "测试配体构象合理性..."
    bust predicted_ligand.sdf -l ligand_true.sdf -p protein.pdb
    
    echo "PoseBusters 测试完成！"
    cd - > /dev/null
}

# 主逻辑
download_test_data
# af3_predict  # 注意：这里需要根据实际情况启用
# run_posebusters

echo ""
echo "=========================================="
echo "AlphaFold 3 PoseBusters 基准测试准备完成！"
echo "测试目录: $TEST_DIR"
echo ""
echo "使用说明:"
echo "1. 首先运行 AlphaFold 3 预测生成配体结构文件"
echo "2. 将生成的配体结构文件重命名为 predicted_ligand.sdf 放到测试目录"
echo "3. 运行 ./test_alphafold3_posebusters.sh 执行 PoseBusters 测试"
echo "=========================================="
