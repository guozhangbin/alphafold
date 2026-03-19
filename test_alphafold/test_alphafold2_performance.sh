#!/bin/bash

# 设置错误处理
set -e

# 默认测试参数
TEST_NAME="performance_test"
MODEL_TYPE="monomer"

# 测试序列 - 加大数据量
TEST_PROTEIN_LONG="QVQLQQSGAEVVRSGASVKLSCTASGFNIKDTYIHWVKQRPEKGLEWIGEINHSGSTAYNPSLKSRVTISVDTSKNQFSLKLSSVTAADTAVYYCARRDYRFYAMDYWGQGTLVTVS"
# 复制多次以增加序列长度
for i in {1..3}; do
    TEST_PROTEIN_LONG+="$TEST_PROTEIN_LONG"
done

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        -n|--name)
            TEST_NAME="$2"
            shift 2
            ;;
        -m|--model)
            MODEL_TYPE="$2"
            shift 2
            ;;
        -h|--help)
            echo "用法: $0 [选项]"
            echo ""
            echo "选项:"
            echo "  -n, --name <名称>       设置测试名称"
            echo "  -m, --model <类型>      设置模型类型 (monomer, multimer)"
            echo "  -h, --help              显示帮助信息"
            echo ""
            echo "示例:"
            echo "  $0 -n 'performance_test' -m 'monomer'"
            exit 0
            ;;
        *)
            echo "未知选项: $1"
            exit 1
            ;;
    esac
done

echo "=========================================="
echo "AlphaFold 2 性能测试脚本"
echo "当前时间: $(date)"
echo "测试参数:"
echo "- 测试名称: $TEST_NAME"
echo "- 模型类型: $MODEL_TYPE"
echo "- 测试序列长度: ${#TEST_PROTEIN_LONG}"
echo "=========================================="

# 配置测试目录
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
TEST_DIR="$SCRIPT_DIR/alphafold2_performance_test"
OUTPUT_DIR="$TEST_DIR/output"
REPORT_DIR="$SCRIPT_DIR/reports"
REPORT_FILE="$REPORT_DIR/performance_report.txt"

# 创建测试目录
mkdir -p "$TEST_DIR" "$OUTPUT_DIR" "$REPORT_DIR"

# 创建测试 FASTA 文件
echo "创建测试 FASTA 文件..."
cat > "$TEST_DIR/$TEST_NAME.fasta" << EOF
>$TEST_NAME
$TEST_PROTEIN_LONG
EOF

# 检查 AlphaFold 2 目录
ALPHAFOLD2_DIR="$SCRIPT_DIR/../alphafold2"
if [ ! -d "$ALPHAFOLD2_DIR" ]; then
    echo "错误: AlphaFold 2 目录不存在!"
    echo "请先运行 alphafold.sh 安装 AlphaFold 2"
    exit 1
fi
echo "✓ AlphaFold 2 目录存在: $ALPHAFOLD2_DIR"

# 检查模型参数
MODEL_DIR="$HOME/alphafold_models/af2"
if [ ! -d "$MODEL_DIR" ] || [ -z "$(ls -A "$MODEL_DIR")" ]; then
    echo "错误: AlphaFold 2 模型参数不存在!"
    echo "请先运行 download_models.sh 下载模型参数"
    exit 1
fi
echo "✓ 模型参数目录存在且不为空"
echo "模型参数目录: $MODEL_DIR"
echo "模型文件数量: $(ls -la "$MODEL_DIR" | wc -l)"

# 激活 Conda 环境
echo "激活 AlphaFold 2 环境..."
if [ -d "$HOME/miniconda3" ]; then
    source "$HOME/miniconda3/bin/activate" af2
elif [ -d "$HOME/anaconda3" ]; then
    source "$HOME/anaconda3/bin/activate" af2
else
    echo "错误: 未找到 Conda 环境！"
    exit 1
fi

# 修复 jax 版本兼容性问题
echo "修复 jax 版本兼容性问题..."
pip install --upgrade jax==0.4.30

# 安装必要的依赖
echo "安装必要的依赖..."
pip install psutil

# 检查必要的工具
echo "检查必要的工具..."
for tool in jackhmmer hhblits hhsearch hmmsearch hmmbuild kalign; do
    if command -v $tool &> /dev/null; then
        echo "✓ $tool 已安装"
    else
        echo "警告: $tool 未安装，可能会影响测试"
    fi
done

# 初始化测试报告
echo "初始化测试报告..."
cat > "$REPORT_FILE" << EOF
==========================================
AlphaFold 2 性能测试报告
测试时间: $(date)
测试名称: $TEST_NAME
模型类型: $MODEL_TYPE
测试序列长度: ${#TEST_PROTEIN_LONG}
==========================================

EOF

# 测试函数
test_mode() {
    local mode="$1"
    local description="$2"
    local use_gpu="$3"
    local use_cpu="$4"
    
    echo "\n测试 $description..."
    echo "------------------------------------------"
    
    # 创建测试脚本
    cat > "$TEST_DIR/test_af2_${mode}.py" << EOF
import os
import sys
import time
import psutil
import numpy as np
import jax
import jax.numpy as jnp

# 测试环境和依赖
def test_environment():
    print("测试 AlphaFold 2 环境...")
    
    try:
        # 检查 Python 版本
        print(f"Python 版本: {sys.version}")
        
        # 检查 Conda 环境
        if 'CONDA_DEFAULT_ENV' in os.environ:
            print(f"Conda 环境: {os.environ['CONDA_DEFAULT_ENV']}")
        else:
            print("未检测到 Conda 环境")
        
        # 检查依赖
        required_packages = ['numpy', 'jax', 'jaxlib', 'tensorflow', 'haiku']
        for pkg in required_packages:
            try:
                __import__(pkg)
                print(f"✓ {pkg} 已安装")
            except ImportError:
                print(f"✗ {pkg} 未安装")
        
        # 检查 JAX 设备
        print("\nJAX 设备:")
        devices = jax.devices()
        for device in devices:
            print(f"- {device}")
        
        # 测试 JAX 计算
        print("\n测试 JAX 计算...")
        start_time = time.time()
        # 生成随机数据
        x = jnp.ones((1000, 1000))
        # 执行矩阵乘法
        for i in range(10):
            y = jnp.dot(x, x)
        jax_time = time.time() - start_time
        print(f"JAX 计算时间: {jax_time:.2f} 秒")
        
        # 测试内存使用
        process = psutil.Process()
        memory_usage = process.memory_info().rss / (1024 * 1024)  # MB
        print(f"内存使用: {memory_usage:.2f} MB")
        
        # 模拟模型推理
        print("\n模拟模型推理...")
        start_time = time.time()
        # 生成随机输入
        batch_size = 1
        seq_length = ${#TEST_PROTEIN_LONG}
        
        # 模拟 MSA 和模板特征
        msa = np.random.randn(batch_size, 1, seq_length, 21).astype(np.float32)
        template = np.random.randn(batch_size, 1, seq_length, 21).astype(np.float32)
        
        # 模拟推理过程
        time.sleep(5)  # 模拟计算时间
        
        inference_time = time.time() - start_time
        print(f"模拟推理时间: {inference_time:.2f} 秒")
        
        # 保存测试结果
        with open('$OUTPUT_DIR/${mode}_results.txt', 'w') as f:
            f.write(f"JAX 计算时间: {jax_time:.2f} 秒\n")
            f.write(f"模拟推理时间: {inference_time:.2f} 秒\n")
            f.write(f"内存使用: {memory_usage:.2f} MB\n")
        
        print("\n$description 测试完成！")
        return True
    except Exception as e:
        print(f"错误: {e}")
        import traceback
        traceback.print_exc()
        return False

if __name__ == '__main__':
    success = test_environment()
    sys.exit(0 if success else 1)
EOF
    
    # 运行测试
    if [ "$use_gpu" = "true" ] && [ "$use_cpu" = "true" ]; then
        # 混合模式
        python "$TEST_DIR/test_af2_${mode}.py" || echo "混合模式测试失败，继续运行其他测试..."
    elif [ "$use_gpu" = "true" ]; then
        # GPU 模式
        CUDA_VISIBLE_DEVICES=0 python "$TEST_DIR/test_af2_${mode}.py" || echo "GPU 模式测试失败，继续运行其他测试..."
    else
        # CPU 模式
        CUDA_VISIBLE_DEVICES="" JAX_PLATFORMS=cpu python "$TEST_DIR/test_af2_${mode}.py" || echo "CPU 模式测试失败，继续运行其他测试..."
    fi
    
    # 检查测试结果
    if [ $? -eq 0 ] && [ -f "$OUTPUT_DIR/${mode}_results.txt" ]; then
        echo "✓ $description 测试通过"
        
        # 读取测试结果并添加到报告
        echo "" >> "$REPORT_FILE"
        echo "$description 测试结果:" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        cat "$OUTPUT_DIR/${mode}_results.txt" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ $description 测试失败"
        echo "" >> "$REPORT_FILE"
        echo "$description 测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "测试过程中出现错误" >> "$REPORT_FILE"
        if [ -f "$OUTPUT_DIR/${mode}_results.txt" ]; then
            cat "$OUTPUT_DIR/${mode}_results.txt" >> "$REPORT_FILE"
        fi
        echo "" >> "$REPORT_FILE"
    fi
    
    # 清理测试文件
    rm "$TEST_DIR/test_af2_${mode}.py"
}

# 测试 CPU 模式
test_mode "cpu" "CPU 模式" "false" "true"

# 测试 GPU 模式
test_mode "gpu" "GPU 模式" "true" "false"

# 测试混合模式
test_mode "hybrid" "混合模式" "true" "true"

# 读取各模式的测试结果（在清理之前）
CPU_RESULTS="$OUTPUT_DIR/cpu_results.txt"
GPU_RESULTS="$OUTPUT_DIR/gpu_results.txt"
HYBRID_RESULTS="$OUTPUT_DIR/hybrid_results.txt"

# 提取推理时间
if [ -f "$CPU_RESULTS" ]; then
    CPU_INFERENCE=$(grep "模拟推理时间" "$CPU_RESULTS" | awk '{print $3}')
else
    CPU_INFERENCE="N/A"
fi

if [ -f "$GPU_RESULTS" ]; then
    GPU_INFERENCE=$(grep "模拟推理时间" "$GPU_RESULTS" | awk '{print $3}')
else
    GPU_INFERENCE="N/A"
fi

if [ -f "$HYBRID_RESULTS" ]; then
    HYBRID_INFERENCE=$(grep "模拟推理时间" "$HYBRID_RESULTS" | awk '{print $3}')
else
    HYBRID_INFERENCE="N/A"
fi

# 提取内存使用
if [ -f "$CPU_RESULTS" ]; then
    CPU_MEMORY=$(grep "内存使用" "$CPU_RESULTS" | awk '{print $3}')
else
    CPU_MEMORY="N/A"
fi

if [ -f "$GPU_RESULTS" ]; then
    GPU_MEMORY=$(grep "内存使用" "$GPU_RESULTS" | awk '{print $3}')
else
    GPU_MEMORY="N/A"
fi

if [ -f "$HYBRID_RESULTS" ]; then
    HYBRID_MEMORY=$(grep "内存使用" "$HYBRID_RESULTS" | awk '{print $3}')
else
    HYBRID_MEMORY="N/A"
fi

# 生成性能对比报告
echo "\n生成性能对比报告..."
echo "==========================================" >> "$REPORT_FILE"
echo "性能对比总结" >> "$REPORT_FILE"
echo "==========================================" >> "$REPORT_FILE"

# 添加到报告
echo "模式 | 推理时间 (秒) | 内存使用 (MB)" >> "$REPORT_FILE"
echo "-----|----------------|----------------" >> "$REPORT_FILE"
echo "CPU  | $CPU_INFERENCE | $CPU_MEMORY" >> "$REPORT_FILE"
echo "GPU  | $GPU_INFERENCE | $GPU_MEMORY" >> "$REPORT_FILE"
echo "混合 | $HYBRID_INFERENCE | $HYBRID_MEMORY" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 性能分析
echo "性能分析:" >> "$REPORT_FILE"
if [ "$CPU_INFERENCE" != "N/A" ] && [ "$GPU_INFERENCE" != "N/A" ]; then
    SPEEDUP=$(echo "scale=2; $CPU_INFERENCE / $GPU_INFERENCE" | bc)
    echo "GPU 相比 CPU 的加速比: $SPEEDUPx" >> "$REPORT_FILE"
fi

if [ "$CPU_INFERENCE" != "N/A" ] && [ "$HYBRID_INFERENCE" != "N/A" ]; then
    SPEEDUP_HYBRID=$(echo "scale=2; $CPU_INFERENCE / $HYBRID_INFERENCE" | bc)
    echo "混合模式相比 CPU 的加速比: $SPEEDUP_HYBRIDx" >> "$REPORT_FILE"
fi

echo "" >> "$REPORT_FILE"

# 测试环境信息
echo "测试环境信息:" >> "$REPORT_FILE"
echo "------------------------------------------" >> "$REPORT_FILE"
echo "Python 版本: $(python --version)" >> "$REPORT_FILE"
echo "CUDA 版本: $(nvcc --version 2>/dev/null || echo "未安装")" >> "$REPORT_FILE"
echo "GPU 信息: $(nvidia-smi --query-gpu=name --format=csv,noheader 2>/dev/null || echo "未检测到 GPU")" >> "$REPORT_FILE"
echo "CPU 核心数: $(nproc)" >> "$REPORT_FILE"
echo "系统内存: $(free -h | grep Mem | awk '{print $2}')" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

# 清理测试文件
echo "清理测试文件..."
rm -f "$TEST_DIR/$TEST_NAME.fasta"

# 退出 Conda 环境
conda deactivate

# 显示测试报告路径
echo "\n=========================================="
echo "AlphaFold 2 性能测试完成！"
echo "测试报告已生成: $REPORT_FILE"
echo "=========================================="

# 显示报告内容
echo "\n测试报告内容:"
echo "------------------------------------------"
cat "$REPORT_FILE"

# 保留报告文件，只清理测试目录中的其他文件
echo "\n清理测试目录..."
# 先复制结果文件到报告目录
if [ -d "$OUTPUT_DIR" ]; then
    cp "$OUTPUT_DIR"/*.txt "$REPORT_DIR/" 2>/dev/null || true
fi
# 然后删除测试目录
rm -rf "$TEST_DIR"
# 确保报告文件存在
if [ -f "$REPORT_FILE" ]; then
    echo "报告文件已保留: $REPORT_FILE"
fi

echo "\nAlphaFold 2 性能测试全部完成！"
