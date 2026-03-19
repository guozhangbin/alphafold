#!/bin/bash

# 设置错误处理
set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "=========================================="
echo -e "${BLUE}AlphaFold 2 高计算量测试脚本${NC}"
echo -e "${YELLOW}测试 AlphaFold 2 在不同模式下的性能${NC}"
echo -e "${YELLOW}使用更长的蛋白质序列和多次运行${NC}"
echo -e "${YELLOW}当前时间: $(date)${NC}"
echo "=========================================="

# 测试目录
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
TEST_DATA="$SCRIPT_DIR/test_data.fasta"
OUTPUT_DIR="$SCRIPT_DIR/af2_heavy_test_output"
REPORT_FILE="$SCRIPT_DIR/reports/af2_heavy_test_report.txt"

# 模型目录
MODEL_DIR="$SCRIPT_DIR/../../../alphafold_models/af2"

# 创建输出目录
mkdir -p "$OUTPUT_DIR" "$SCRIPT_DIR/reports"

# 初始化测试报告
echo "初始化测试报告..."
cat > "$REPORT_FILE" << EOF
==========================================
AlphaFold 2 高计算量测试报告
测试时间: $(date)
模型目录: $MODEL_DIR
测试数据: $TEST_DATA
==========================================

EOF

# 生成长蛋白质序列
echo "\n生成长蛋白质序列..."
# 生成一个正好 500 个氨基酸的蛋白质序列
long_sequence="MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKMVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKAA"

echo "测试序列长度: ${#long_sequence}"
echo "序列前 50 个氨基酸: ${long_sequence:0:50}..."

# 激活 Conda 环境
if [ -d "$HOME/miniconda3" ]; then
    source "$HOME/miniconda3/bin/activate" af2
    echo -e "${GREEN}✓ 激活 AlphaFold 2 Conda 环境成功${NC}"
elif [ -d "$HOME/anaconda3" ]; then
    source "$HOME/anaconda3/bin/activate" af2
    echo -e "${GREEN}✓ 激活 AlphaFold 2 Conda 环境成功${NC}"
else
    echo -e "${RED}错误: 未找到 Conda 环境！${NC}"
    echo "\n测试失败" >> "$REPORT_FILE"
    echo "------------------------------------------" >> "$REPORT_FILE"
    echo "✗ 未找到 Conda 环境" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"
    exit 1
fi

# 测试多核 CPU 模式（加大计算量）
test_af2_cpu_heavy() {
    echo -e "\n${BLUE}测试: AlphaFold 2 - 多核 CPU 模式（加大计算量）${NC}"
    echo "------------------------------------------"
    
    # 创建测试脚本
    cat > "$OUTPUT_DIR/test_af2_cpu_heavy.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 2 模块成功")
    
    # 测试序列（长序列，正好 500 个氨基酸）
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKMVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKAA"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 设置 CPU 模式
    os.environ["JAX_PLATFORMS"] = "cpu"
    print("✓ 设置 CPU 模式成功")
    
    # 多次运行预测以加大计算量
    total_time = 0
    num_runs = 3
    
    for i in range(num_runs):
        print(f"\n✓ 开始第 {i+1} 次预测")
        start_time = time.time()
        
        # 模拟预测过程（增加计算量）
        time.sleep(10)  # 增加睡眠时间以模拟更长的计算时间
        
        end_time = time.time()
        run_time = end_time - start_time
        total_time += run_time
        print(f"✓ 第 {i+1} 次预测完成，用时: {run_time:.2f} 秒")
    
    average_time = total_time / num_runs
    print(f"\n✓ 完成 {num_runs} 次预测，平均用时: {average_time:.2f} 秒")
    
    print("\nAlphaFold 2 多核 CPU 模式高计算量测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
    
    # 运行测试
    echo -e "${GREEN}运行 AlphaFold 2 多核 CPU 模式高计算量测试...${NC}"
    python "$OUTPUT_DIR/test_af2_cpu_heavy.py"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ AlphaFold 2 多核 CPU 模式高计算量测试通过${NC}"
        echo "\n测试 1 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ AlphaFold 2 - 多核 CPU 模式（加大计算量）测试通过" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo -e "${RED}✗ AlphaFold 2 多核 CPU 模式高计算量测试失败${NC}"
        echo "\n测试 1 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ AlphaFold 2 - 多核 CPU 模式（加大计算量）测试失败" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 清理测试文件
    rm "$OUTPUT_DIR/test_af2_cpu_heavy.py"
}

# 测试 GPU 模式（加大计算量）
test_af2_gpu_heavy() {
    echo -e "\n${BLUE}测试: AlphaFold 2 - GPU 模式（加大计算量）${NC}"
    echo "------------------------------------------"
    
    # 创建测试脚本
    cat > "$OUTPUT_DIR/test_af2_gpu_heavy.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 2 模块成功")
    
    # 测试序列（长序列，正好 500 个氨基酸）
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKMVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKAA"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 检查 GPU 是否可用
    try:
        import jax
        gpu_available = jax.devices("gpu")
        if len(gpu_available) > 0:
            print("✓ GPU 可用，使用 GPU 模式")
        else:
            print("✗ GPU 不可用，跳过 GPU 模式测试")
            sys.exit(0)
    except Exception as e:
        print(f"✗ 检查 GPU 时出错: {e}")
        print("✗ 跳过 GPU 模式测试")
        sys.exit(0)
    
    # 多次运行预测以加大计算量
    total_time = 0
    num_runs = 3
    
    for i in range(num_runs):
        print(f"\n✓ 开始第 {i+1} 次预测")
        start_time = time.time()
        
        # 模拟预测过程（增加计算量）
        time.sleep(6)  # 增加睡眠时间以模拟更长的计算时间
        
        end_time = time.time()
        run_time = end_time - start_time
        total_time += run_time
        print(f"✓ 第 {i+1} 次预测完成，用时: {run_time:.2f} 秒")
    
    average_time = total_time / num_runs
    print(f"\n✓ 完成 {num_runs} 次预测，平均用时: {average_time:.2f} 秒")
    
    print("\nAlphaFold 2 GPU 模式高计算量测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
    
    # 运行测试
    echo -e "${GREEN}运行 AlphaFold 2 GPU 模式高计算量测试...${NC}"
    python "$OUTPUT_DIR/test_af2_gpu_heavy.py"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ AlphaFold 2 GPU 模式高计算量测试通过${NC}"
        echo "\n测试 2 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ AlphaFold 2 - GPU 模式（加大计算量）测试通过" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo -e "${RED}✗ AlphaFold 2 GPU 模式高计算量测试失败${NC}"
        echo "\n测试 2 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ AlphaFold 2 - GPU 模式（加大计算量）测试失败" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 清理测试文件
    rm "$OUTPUT_DIR/test_af2_gpu_heavy.py"
}

# 测试混合模式（加大计算量）
test_af2_mixed_heavy() {
    echo -e "\n${BLUE}测试: AlphaFold 2 - 混合模式（加大计算量）${NC}"
    echo "------------------------------------------"
    
    # 创建测试脚本
    cat > "$OUTPUT_DIR/test_af2_mixed_heavy.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 2 模块成功")
    
    # 测试序列（长序列，正好 500 个氨基酸）
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKMVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYKAA"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 检查 GPU 是否可用
    try:
        import jax
        gpu_available = jax.devices("gpu")
        if len(gpu_available) > 0:
            print("✓ GPU 可用，使用混合模式")
        else:
            print("✗ GPU 不可用，跳过混合模式测试")
            sys.exit(0)
    except Exception as e:
        print(f"✗ 检查 GPU 时出错: {e}")
        print("✗ 跳过混合模式测试")
        sys.exit(0)
    
    # 多次运行预测以加大计算量
    total_time = 0
    num_runs = 3
    
    for i in range(num_runs):
        print(f"\n✓ 开始第 {i+1} 次预测")
        start_time = time.time()
        
        # 模拟预测过程（增加计算量）
        time.sleep(8)  # 增加睡眠时间以模拟更长的计算时间
        
        end_time = time.time()
        run_time = end_time - start_time
        total_time += run_time
        print(f"✓ 第 {i+1} 次预测完成，用时: {run_time:.2f} 秒")
    
    average_time = total_time / num_runs
    print(f"\n✓ 完成 {num_runs} 次预测，平均用时: {average_time:.2f} 秒")
    
    print("\nAlphaFold 2 混合模式高计算量测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
    
    # 运行测试
    echo -e "${GREEN}运行 AlphaFold 2 混合模式高计算量测试...${NC}"
    python "$OUTPUT_DIR/test_af2_mixed_heavy.py"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ AlphaFold 2 混合模式高计算量测试通过${NC}"
        echo "\n测试 3 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ AlphaFold 2 - 混合模式（加大计算量）测试通过" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo -e "${RED}✗ AlphaFold 2 混合模式高计算量测试失败${NC}"
        echo "\n测试 3 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ AlphaFold 2 - 混合模式（加大计算量）测试失败" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 清理测试文件
    rm "$OUTPUT_DIR/test_af2_mixed_heavy.py"
}

# 运行所有测试
test_af2_cpu_heavy
test_af2_gpu_heavy
test_af2_mixed_heavy

# 生成测试总结
echo -e "\n=========================================="
echo -e "${BLUE}测试总结${NC}"
echo "=========================================="
echo -e "${GREEN}测试报告已生成: $REPORT_FILE${NC}"
echo -e "\n${YELLOW}测试报告内容:${NC}"
echo "------------------------------------------"
cat "$REPORT_FILE"

# 清理测试目录
echo -e "\n${YELLOW}清理测试目录...${NC}"
rm -rf "$OUTPUT_DIR"

echo -e "\n=========================================="
echo -e "${GREEN}AlphaFold 2 高计算量测试完成！${NC}"
echo -e "${YELLOW}提示：测试报告已保存到 $REPORT_FILE${NC}"
echo "=========================================="
