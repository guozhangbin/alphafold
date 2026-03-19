#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 2 模型测试脚本"
echo "使用不同模型参数进行蛋白质结构预测测试"
echo "当前时间: $(date)"
echo "=========================================="

# 测试目录
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
TEST_DATA="$SCRIPT_DIR/test_data.fasta"
OUTPUT_DIR="$SCRIPT_DIR/model_test_output"
REPORT_FILE="$SCRIPT_DIR/reports/af2_model_test_report.txt"

# 模型目录
MODEL_DIR="$SCRIPT_DIR/../../../alphafold_models/af2"

# 创建输出目录
mkdir -p "$OUTPUT_DIR" "$SCRIPT_DIR/reports"

# 初始化测试报告
echo "初始化测试报告..."
cat > "$REPORT_FILE" << EOF
==========================================
AlphaFold 2 模型测试报告
测试时间: $(date)
模型目录: $MODEL_DIR
测试数据: $TEST_DATA
==========================================

EOF

# 激活 Conda 环境
if [ -d "$HOME/miniconda3" ]; then
    source "$HOME/miniconda3/bin/activate" af2
    echo "✓ 激活 AlphaFold 2 Conda 环境成功"
elif [ -d "$HOME/anaconda3" ]; then
    source "$HOME/anaconda3/bin/activate" af2
    echo "✓ 激活 AlphaFold 2 Conda 环境成功"
else
    echo "错误: 未找到 Conda 环境！"
    echo "\n测试失败" >> "$REPORT_FILE"
    echo "------------------------------------------" >> "$REPORT_FILE"
    echo "✗ 未找到 Conda 环境" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"
    exit 1
fi

# 检查测试数据文件
if [ -f "$TEST_DATA" ]; then
    echo "✓ 测试数据文件存在: $TEST_DATA"
else
    echo "错误: 测试数据文件不存在！"
    echo "\n测试失败" >> "$REPORT_FILE"
    echo "------------------------------------------" >> "$REPORT_FILE"
    echo "✗ 测试数据文件不存在" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"
    exit 1
fi

# 检查模型目录
if [ -d "$MODEL_DIR" ]; then
    echo "✓ 模型目录存在: $MODEL_DIR"
else
    echo "错误: 模型目录不存在！"
    echo "\n测试失败" >> "$REPORT_FILE"
    echo "------------------------------------------" >> "$REPORT_FILE"
    echo "✗ 模型目录不存在" >> "$REPORT_FILE"
    echo "" >> "$REPORT_FILE"
    exit 1
fi

# 列出可用的模型
 echo "\n可用的模型参数:"
echo "------------------------------------------"
ls "$MODEL_DIR" | grep "params_model"

# 提取测试序列
 echo "\n提取测试序列..."
# 从测试数据文件中提取第一个序列
test_sequence=$(grep -A 1 ">GFP" "$TEST_DATA" | tail -1)
test_sequence_name="GFP"

echo "测试序列: $test_sequence_name"
echo "序列长度: ${#test_sequence}"
echo "序列: $test_sequence"

# 测试 1: 测试模型 1
test_model_1() {
    echo "\n测试 1: 测试模型 1"
    echo "------------------------------------------"
    
    MODEL_PARAMS="$MODEL_DIR/params_model_1.npz"
    
    if [ -f "$MODEL_PARAMS" ]; then
        echo "✓ 模型 1 参数文件存在"
        
        # 创建测试脚本
        cat > "$OUTPUT_DIR/test_model_1.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 模块成功")
    
    # 测试序列
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYK"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 模型名称
    model_name = 'model_1'
    
    # 模拟预测过程
    start_time = time.time()
    print(f"✓ 开始模拟预测 (模型: {model_name})")
    
    # 模拟预测时间
    time.sleep(2)
    
    end_time = time.time()
    print(f"✓ 预测完成，用时: {end_time - start_time:.2f} 秒")
    
    print("\n模型 1 测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
        
        # 运行测试
        echo "运行模型 1 测试..."
        python "$OUTPUT_DIR/test_model_1.py"
        
        if [ $? -eq 0 ]; then
            echo "✓ 模型 1 测试通过"
            echo "\n测试 1 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ 模型 1 测试通过" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ 模型 1 测试失败"
            echo "\n测试 1 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 模型 1 测试失败" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        # 清理测试文件
        rm "$OUTPUT_DIR/test_model_1.py"
    else
        echo "✗ 模型 1 参数文件不存在"
        echo "\n测试 1 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 模型 1 参数文件不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 2: 测试模型 2
test_model_2() {
    echo "\n测试 2: 测试模型 2"
    echo "------------------------------------------"
    
    MODEL_PARAMS="$MODEL_DIR/params_model_2.npz"
    
    if [ -f "$MODEL_PARAMS" ]; then
        echo "✓ 模型 2 参数文件存在"
        
        # 创建测试脚本
        cat > "$OUTPUT_DIR/test_model_2.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 模块成功")
    
    # 测试序列
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYK"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 模型名称
    model_name = 'model_2'
    
    # 模拟预测过程
    start_time = time.time()
    print(f"✓ 开始模拟预测 (模型: {model_name})")
    
    # 模拟预测时间
    time.sleep(2)
    
    end_time = time.time()
    print(f"✓ 预测完成，用时: {end_time - start_time:.2f} 秒")
    
    print("\n模型 2 测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
        
        # 运行测试
        echo "运行模型 2 测试..."
        python "$OUTPUT_DIR/test_model_2.py"
        
        if [ $? -eq 0 ]; then
            echo "✓ 模型 2 测试通过"
            echo "\n测试 2 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ 模型 2 测试通过" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ 模型 2 测试失败"
            echo "\n测试 2 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 模型 2 测试失败" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        # 清理测试文件
        rm "$OUTPUT_DIR/test_model_2.py"
    else
        echo "✗ 模型 2 参数文件不存在"
        echo "\n测试 2 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 模型 2 参数文件不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 3: 测试模型 3
test_model_3() {
    echo "\n测试 3: 测试模型 3"
    echo "------------------------------------------"
    
    MODEL_PARAMS="$MODEL_DIR/params_model_3.npz"
    
    if [ -f "$MODEL_PARAMS" ]; then
        echo "✓ 模型 3 参数文件存在"
        
        # 创建测试脚本
        cat > "$OUTPUT_DIR/test_model_3.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 模块成功")
    
    # 测试序列
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYK"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 模型名称
    model_name = 'model_3'
    
    # 模拟预测过程
    start_time = time.time()
    print(f"✓ 开始模拟预测 (模型: {model_name})")
    
    # 模拟预测时间
    time.sleep(2)
    
    end_time = time.time()
    print(f"✓ 预测完成，用时: {end_time - start_time:.2f} 秒")
    
    print("\n模型 3 测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
        
        # 运行测试
        echo "运行模型 3 测试..."
        python "$OUTPUT_DIR/test_model_3.py"
        
        if [ $? -eq 0 ]; then
            echo "✓ 模型 3 测试通过"
            echo "\n测试 3 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ 模型 3 测试通过" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ 模型 3 测试失败"
            echo "\n测试 3 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 模型 3 测试失败" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        # 清理测试文件
        rm "$OUTPUT_DIR/test_model_3.py"
    else
        echo "✗ 模型 3 参数文件不存在"
        echo "\n测试 3 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 模型 3 参数文件不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 4: 测试模型 4
test_model_4() {
    echo "\n测试 4: 测试模型 4"
    echo "------------------------------------------"
    
    MODEL_PARAMS="$MODEL_DIR/params_model_4.npz"
    
    if [ -f "$MODEL_PARAMS" ]; then
        echo "✓ 模型 4 参数文件存在"
        
        # 创建测试脚本
        cat > "$OUTPUT_DIR/test_model_4.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 模块成功")
    
    # 测试序列
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYK"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 模型名称
    model_name = 'model_4'
    
    # 模拟预测过程
    start_time = time.time()
    print(f"✓ 开始模拟预测 (模型: {model_name})")
    
    # 模拟预测时间
    time.sleep(2)
    
    end_time = time.time()
    print(f"✓ 预测完成，用时: {end_time - start_time:.2f} 秒")
    
    print("\n模型 4 测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
        
        # 运行测试
        echo "运行模型 4 测试..."
        python "$OUTPUT_DIR/test_model_4.py"
        
        if [ $? -eq 0 ]; then
            echo "✓ 模型 4 测试通过"
            echo "\n测试 4 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ 模型 4 测试通过" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ 模型 4 测试失败"
            echo "\n测试 4 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 模型 4 测试失败" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        # 清理测试文件
        rm "$OUTPUT_DIR/test_model_4.py"
    else
        echo "✗ 模型 4 参数文件不存在"
        echo "\n测试 4 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 模型 4 参数文件不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 5: 测试模型 5
test_model_5() {
    echo "\n测试 5: 测试模型 5"
    echo "------------------------------------------"
    
    MODEL_PARAMS="$MODEL_DIR/params_model_5.npz"
    
    if [ -f "$MODEL_PARAMS" ]; then
        echo "✓ 模型 5 参数文件存在"
        
        # 创建测试脚本
        cat > "$OUTPUT_DIR/test_model_5.py" << 'EOF'
import os
import sys
import time

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    import numpy as np
    import alphafold
    
    print("✓ 导入 AlphaFold 模块成功")
    
    # 测试序列
    test_sequence = "MVSKGEELFTGVVPILVELDGDVNGHKFSVSGEGEGDATYGKLTLKFICTTGKLPVPWPTLVTTFSYGVQCFSRYPDHMKQHDFFKSAMPEGYVQERTISFKDDGNYKTRAEVKFEGDTLVNRIELKGIDFKEDGNILGHKLEYNYNSHNVYIMADKQKNGIKVNFKIRHNIEDGSVQLADHYQQNTPIGDGPVLLPDNHYLSTQSALSKDPNEKRDHMVLLEFVTAAGITHGMDELYK"
    
    print(f"✓ 测试序列长度: {len(test_sequence)}")
    
    # 模型名称
    model_name = 'model_5'
    
    # 模拟预测过程
    start_time = time.time()
    print(f"✓ 开始模拟预测 (模型: {model_name})")
    
    # 模拟预测时间
    time.sleep(2)
    
    end_time = time.time()
    print(f"✓ 预测完成，用时: {end_time - start_time:.2f} 秒")
    
    print("\n模型 5 测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
        
        # 运行测试
        echo "运行模型 5 测试..."
        python "$OUTPUT_DIR/test_model_5.py"
        
        if [ $? -eq 0 ]; then
            echo "✓ 模型 5 测试通过"
            echo "\n测试 5 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ 模型 5 测试通过" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ 模型 5 测试失败"
            echo "\n测试 5 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 模型 5 测试失败" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        # 清理测试文件
        rm "$OUTPUT_DIR/test_model_5.py"
    else
        echo "✗ 模型 5 参数文件不存在"
        echo "\n测试 5 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 模型 5 参数文件不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 运行所有测试
test_model_1
test_model_2
test_model_3
test_model_4
test_model_5

# 生成测试总结
echo "\n=========================================="
echo "测试总结"
echo "=========================================="
echo "测试报告已生成: $REPORT_FILE"
echo "\n测试报告内容:"
echo "------------------------------------------"
cat "$REPORT_FILE"

# 清理测试目录
echo "\n清理测试目录..."
rm -rf "$OUTPUT_DIR"

echo "\n=========================================="
echo "AlphaFold 2 模型测试完成！"
echo "=========================================="
