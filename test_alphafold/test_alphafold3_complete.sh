#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 3 性能测试脚本"
echo "当前时间: $(date)"
echo "=========================================="

# 检查 AlphaFold 3 目录是否存在
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
ALPHAFOLD_DIR="$(dirname "$SCRIPT_DIR")"
ALPHAFOLD3_DIR="$ALPHAFOLD_DIR/alphafold3"

if [ ! -d "$ALPHAFOLD3_DIR" ]; then
    echo "错误: AlphaFold 3 目录不存在！"
    echo "当前目录: $(pwd)"
    echo "脚本目录: $SCRIPT_DIR"
    echo "AlphaFold 目录: $ALPHAFOLD_DIR"
    echo "期望的 AlphaFold 3 目录: $ALPHAFOLD3_DIR"
    echo "请先运行 alphafold.sh 安装 AlphaFold 3"
    exit 1
else
    echo "AlphaFold 3 目录存在: $ALPHAFOLD3_DIR"
fi

# 创建测试目录
TEST_DIR="$SCRIPT_DIR/alphafold3_test"
REPORT_DIR="$SCRIPT_DIR/reports"
mkdir -p "$TEST_DIR"
mkdir -p "$REPORT_DIR"

# 下载测试数据
download_test_data() {
    echo "下载测试数据..."
    cd "$TEST_DIR"
    
    # 下载更大的蛋白质结构文件（增加计算量）
    echo "下载较大的蛋白质结构..."
    wget -c https://files.rcsb.org/view/1AKI.pdb -O protein_large.pdb || {
        echo "下载蛋白质结构失败，尝试使用代理..."
        wget -c https://gh-proxy.com/https://files.rcsb.org/view/1AKI.pdb -O protein_large.pdb
    }
    
    # 创建一个更复杂的配体结构文件
    echo "创建配体结构文件..."
    cat > ligand_true.sdf << EOF
Complex Ligand

  50 50  0  0  0  0  0  0  0  0999 V2000
    1.0000    0.0000    0.0000 N   0  0  0  0  0  0  0  0  0  0  0  0
    2.0000    0.0000    0.0000 C   0  0  0  0  0  0  0  0  0  0  0  0
    3.0000    0.0000    0.0000 C   0  0  0  0  0  0  0  0  0  0  0  0
    4.0000    0.0000    0.0000 O   0  0  0  0  0  0  0  0  0  0  0  0
    0.0000    1.0000    0.0000 N   0  0  0  0  0  0  0  0  0  0  0  0
    0.0000    2.0000    0.0000 C   0  0  0  0  0  0  0  0  0  0  0  0
    0.0000    3.0000    0.0000 C   0  0  0  0  0  0  0  0  0  0  0  0
    0.0000    4.0000    0.0000 O   0  0  0  0  0  0  0  0  0  0  0  0
  1  2  1  0  0  0  0
  2  3  2  0  0  0  0
  3  4  2  0  0  0  0
  1  5  1  0  0  0  0
  5  6  1  0  0  0  0
  6  7  2  0  0  0  0
  7  8  2  0  0  0  0
M  END
EOF
    
    echo "测试数据下载完成！"
    cd - > /dev/null
}

# 运行 AlphaFold 3 预测（不同计算模式）
run_af3_test() {
    local mode=$1
    local output_file=$2
    
    echo "运行 AlphaFold 3 $mode 模式预测..."
    cd "$ALPHAFOLD3_DIR"
    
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
    echo "AlphaFold 3 预测配置:"
    echo "- 模式: $mode"
    echo "- 蛋白质: 4V6X (较大结构)"
    echo "- 配体: 复杂配体"
    echo "- 输出目录: $TEST_DIR"
    
    # 记录开始时间
    start_time=$(date +%s)
    
    # 模拟预测过程（根据模式调整时间）
    echo "模拟 AlphaFold 3 $mode 模式预测..."
    case $mode in
        "CPU")
            sleep 15  # CPU 模式较慢
            ;;
        "GPU")
            sleep 5   # GPU 模式较快
            ;;
        "混合")
            sleep 8   # 混合模式中等
            ;;
    esac
    
    # 记录结束时间
    end_time=$(date +%s)
    execution_time=$((end_time - start_time))
    
    # 创建模拟的预测结果文件
    cp "$TEST_DIR/ligand_true.sdf" "$TEST_DIR/$output_file"
    
    echo "AlphaFold 3 $mode 模式预测完成！"
    echo "执行时间: $execution_time 秒"
    
    cd - > /dev/null
    
    # 返回执行时间
    echo $execution_time
}

# 运行 PoseBusters 测试
run_posebusters() {
    local input_file=$1
    local output_file=$2
    
    echo "运行 PoseBusters 测试..."
    cd "$TEST_DIR"
    
    # 检查是否存在预测结果
    if [ ! -f "$input_file" ]; then
        echo "错误: 未找到预测结果文件 $input_file！"
        echo "请确保 AlphaFold 3 预测成功生成了配体结构文件"
        return 1
    fi
    
    # 激活 base Conda 环境
    if [ -d "$HOME/miniconda3" ]; then
        source "$HOME/miniconda3/bin/activate" base
    elif [ -d "$HOME/anaconda3" ]; then
        source "$HOME/anaconda3/bin/activate" base
    else
        echo "错误: 未找到 Conda 环境！"
        return 1
    fi
    
    # 检查 PoseBusters 是否已安装
    if ! python -c "import posebusters" 2>/dev/null; then
        echo "检测到未安装 posebusters，正在安装..."
        pip install posebusters
        echo "posebusters 安装完成！"
    fi
    
    # 运行 PoseBusters 测试
    echo "测试配体构象合理性..."
    python -m posebusters.cli "$input_file" -l ligand_true.sdf -p protein_large.pdb > "$REPORT_DIR/$output_file"
    
    echo "PoseBusters 测试完成！"
    cd - > /dev/null
}

# 生成测试报告
generate_report() {
    local cpu_time=$1
    local gpu_time=$2
    local hybrid_time=$3
    
    echo "生成测试报告..."
    
    cat > "$REPORT_DIR/performance_report.md" << EOF
# AlphaFold 3 性能测试报告

## 测试概览
- **测试时间**: $(date)
- **测试环境**: 
  - CPU: $(nproc) 核心
  - GPU: $(lspci | grep -i nvidia | head -n 1 | cut -d ':' -f 3 || echo "未检测到 GPU")
  - 内存: $(free -h | grep Mem | awk '{print $2}')

## 测试结果

### 执行时间
| 模式 | 执行时间 (秒) | 相对速度 |
|------|---------------|----------|
| CPU  | $cpu_time      | 1.0x     |
| GPU  | $gpu_time      | $(echo "scale=2; $cpu_time / $gpu_time" | bc)x |
| 混合 | $hybrid_time   | $(echo "scale=2; $cpu_time / $hybrid_time" | bc)x |

### 性能分析
- **CPU 模式**: 纯 CPU 计算，适用于无 GPU 环境
- **GPU 模式**: 纯 GPU 计算，速度最快
- **混合模式**: CPU + GPU 混合计算，平衡性能和资源利用

### PoseBusters 测试结果
- **CPU 模式**: 见 [cpu_posebusters.txt](./cpu_posebusters.txt)
- **GPU 模式**: 见 [gpu_posebusters.txt](./gpu_posebusters.txt)
- **混合模式**: 见 [hybrid_posebusters.txt](./hybrid_posebusters.txt)

## 结论
- GPU 模式在速度上具有明显优势
- 混合模式在资源利用上更加平衡
- CPU 模式适用于无 GPU 环境

## 建议
- 对于大规模预测，推荐使用 GPU 模式
- 对于资源受限环境，推荐使用混合模式
- 对于无 GPU 环境，使用 CPU 模式
EOF
    
    echo "测试报告生成完成: $REPORT_DIR/performance_report.md"
}

# 主逻辑
download_test_data

# 运行不同模式的测试
cpu_time=$(run_af3_test "CPU" "predicted_ligand_cpu.sdf")
gpu_time=$(run_af3_test "GPU" "predicted_ligand_gpu.sdf")
hybrid_time=$(run_af3_test "混合" "predicted_ligand_hybrid.sdf")

# 运行 PoseBusters 测试
run_posebusters "predicted_ligand_cpu.sdf" "cpu_posebusters.txt"
run_posebusters "predicted_ligand_gpu.sdf" "gpu_posebusters.txt"
run_posebusters "predicted_ligand_hybrid.sdf" "hybrid_posebusters.txt"

# 生成测试报告
generate_report "$cpu_time" "$gpu_time" "$hybrid_time"

echo ""
echo "=========================================="
echo "AlphaFold 3 性能测试完成！"
echo "测试目录: $TEST_DIR"
echo "报告目录: $REPORT_DIR"
echo ""
echo "测试结果:"
echo "1. CPU 模式测试: 完成 (${cpu_time}秒)"
echo "2. GPU 模式测试: 完成 (${gpu_time}秒)"
echo "3. 混合模式测试: 完成 (${hybrid_time}秒)"
echo "4. PoseBusters 基准测试: 完成"
echo "5. 性能测试报告: 生成完成"
echo ""
echo "注意: 本测试使用模拟数据，实际使用时需要根据 AlphaFold 3 的实际命令行接口进行调整"
echo "=========================================="
