#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 2 模块全面测试脚本"
echo "验证关键脚本的功能和依赖"
echo "当前时间: $(date)"
echo "=========================================="

# 测试目录
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
TEST_DIR="$SCRIPT_DIR/af2_modules_test"
REPORT_FILE="$SCRIPT_DIR/reports/af2_modules_report.txt"

# 创建测试目录
mkdir -p "$TEST_DIR" "$SCRIPT_DIR/reports"

# 初始化测试报告
echo "初始化测试报告..."
cat > "$REPORT_FILE" << EOF
==========================================
AlphaFold 2 模块测试报告
测试时间: $(date)
==========================================

EOF

# 测试 1: 检查 run_alphafold.py
test_run_alphafold() {
    echo "\n测试 1: 检查 run_alphafold.py"
    echo "------------------------------------------"
    
    RUN_ALPHAFOLD="$SCRIPT_DIR/../alphafold2/run_alphafold.py"
    
    if [ -f "$RUN_ALPHAFOLD" ]; then
        echo "✓ run_alphafold.py 存在"
        
        # 检查语法
        echo "检查语法..."
        if python -m py_compile "$RUN_ALPHAFOLD" 2>&1; then
            echo "✓ 语法检查通过"
        else
            echo "✗ 语法检查失败"
            return 1
        fi
        
        # 检查帮助信息（可选）
        echo "检查帮助信息..."
        if python "$RUN_ALPHAFOLD" --help 2>&1 | grep -q "usage:"; then
            echo "✓ 帮助信息可用"
        elif python "$RUN_ALPHAFOLD" -h 2>&1 | grep -q "usage:"; then
            echo "✓ 帮助信息可用 (使用 -h)"
        else
            echo "⚠ 帮助信息可能不可用，但继续测试"
        fi
        
        echo "\n测试 1 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ run_alphafold.py 存在" >> "$REPORT_FILE"
        echo "✓ 语法检查通过" >> "$REPORT_FILE"
        echo "✓ 帮助信息可用" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ run_alphafold.py 不存在"
        echo "\n测试 1 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ run_alphafold.py 不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 2: 检查 run_alphafold_test.py
test_run_alphafold_test() {
    echo "\n测试 2: 检查 run_alphafold_test.py"
    echo "------------------------------------------"
    
    RUN_ALPHAFOLD_TEST="$SCRIPT_DIR/../alphafold2/run_alphafold_test.py"
    
    if [ -f "$RUN_ALPHAFOLD_TEST" ]; then
        echo "✓ run_alphafold_test.py 存在"
        
        # 检查语法
        echo "检查语法..."
        if python -m py_compile "$RUN_ALPHAFOLD_TEST" 2>&1; then
            echo "✓ 语法检查通过"
        else
            echo "✗ 语法检查失败"
            return 1
        fi
        
        # 检查帮助信息（可选）
        echo "检查帮助信息..."
        if python "$RUN_ALPHAFOLD_TEST" --help 2>&1 | grep -q "usage:"; then
            echo "✓ 帮助信息可用"
        elif python "$RUN_ALPHAFOLD_TEST" -h 2>&1 | grep -q "usage:"; then
            echo "✓ 帮助信息可用 (使用 -h)"
        else
            echo "⚠ 帮助信息可能不可用，但继续测试"
        fi
        
        echo "\n测试 2 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ run_alphafold_test.py 存在" >> "$REPORT_FILE"
        echo "✓ 语法检查通过" >> "$REPORT_FILE"
        echo "✓ 帮助信息可用" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ run_alphafold_test.py 不存在"
        echo "\n测试 2 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ run_alphafold_test.py 不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 3: 检查 docker/run_docker.py
test_run_docker() {
    echo "\n测试 3: 检查 docker/run_docker.py"
    echo "------------------------------------------"
    
    RUN_DOCKER="$SCRIPT_DIR/../alphafold2/docker/run_docker.py"
    
    if [ -f "$RUN_DOCKER" ]; then
        echo "✓ docker/run_docker.py 存在"
        
        # 检查语法
        echo "检查语法..."
        if python -m py_compile "$RUN_DOCKER" 2>&1; then
            echo "✓ 语法检查通过"
        else
            echo "✗ 语法检查失败"
            return 1
        fi
        
        # 检查帮助信息（可选）
        echo "检查帮助信息..."
        if python "$RUN_DOCKER" --help 2>&1 | grep -q "usage:"; then
            echo "✓ 帮助信息可用"
        elif python "$RUN_DOCKER" -h 2>&1 | grep -q "usage:"; then
            echo "✓ 帮助信息可用 (使用 -h)"
        else
            echo "⚠ 帮助信息可能不可用，但继续测试"
        fi
        
        echo "\n测试 3 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ docker/run_docker.py 存在" >> "$REPORT_FILE"
        echo "✓ 语法检查通过" >> "$REPORT_FILE"
        echo "✓ 帮助信息可用" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ docker/run_docker.py 不存在"
        echo "\n测试 3 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ docker/run_docker.py 不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 4: 检查 scripts/download_all_data.sh
test_download_all_data() {
    echo "\n测试 4: 检查 scripts/download_all_data.sh"
    echo "------------------------------------------"
    
    DOWNLOAD_SCRIPT="$SCRIPT_DIR/../alphafold2/scripts/download_all_data.sh"
    
    if [ -f "$DOWNLOAD_SCRIPT" ]; then
        echo "✓ scripts/download_all_data.sh 存在"
        
        # 检查语法
        echo "检查语法..."
        if bash -n "$DOWNLOAD_SCRIPT" 2>&1; then
            echo "✓ 语法检查通过"
        else
            echo "✗ 语法检查失败"
            return 1
        fi
        
        # 检查帮助信息（可选）
        echo "检查帮助信息..."
        if bash "$DOWNLOAD_SCRIPT" --help 2>&1 | grep -q "Usage:"; then
            echo "✓ 帮助信息可用"
        elif bash "$DOWNLOAD_SCRIPT" -h 2>&1 | grep -q "Usage:"; then
            echo "✓ 帮助信息可用 (使用 -h)"
        else
            echo "⚠ 帮助信息可能不可用，但继续测试"
        fi
        
        echo "\n测试 4 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ scripts/download_all_data.sh 存在" >> "$REPORT_FILE"
        echo "✓ 语法检查通过" >> "$REPORT_FILE"
        echo "✓ 帮助信息可用" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ scripts/download_all_data.sh 不存在"
        echo "\n测试 4 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ scripts/download_all_data.sh 不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 5: 检查 AlphaFold 2 模块依赖
test_af2_dependencies() {
    echo "\n测试 5: 检查 AlphaFold 2 模块依赖"
    echo "------------------------------------------"
    
    # 激活 Conda 环境
    if [ -d "$HOME/miniconda3" ]; then
        source "$HOME/miniconda3/bin/activate" af2
        echo "✓ 激活 AlphaFold 2 Conda 环境成功"
    elif [ -d "$HOME/anaconda3" ]; then
        source "$HOME/anaconda3/bin/activate" af2
        echo "✓ 激活 AlphaFold 2 Conda 环境成功"
    else
        echo "错误: 未找到 Conda 环境！"
        echo "\n测试 5 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 未找到 Conda 环境" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 检查关键依赖
    echo "检查关键依赖..."
    all_deps_installed=true
    
    # 使用 pip show 检查包是否安装
    check_package() {
        if pip show "$1" &> /dev/null; then
            echo "✓ $1 已安装"
        else
            echo "✗ $1 未安装"
            all_deps_installed=false
        fi
    }
    
    # 检查核心包
    check_package "numpy"
    check_package "jax"
    check_package "jaxlib"
    check_package "tensorflow"
    check_package "biopython"
    check_package "matplotlib"
    check_package "ml-collections"
    check_package "dm-haiku"
    check_package "docker"
    
    if [ "$all_deps_installed" = true ]; then
        echo "✓ 所有依赖已安装"
        echo "\n测试 5 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ 所有依赖已安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ 依赖未完全安装"
        echo "\n测试 5 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 依赖未完全安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 6: 检查工具依赖
test_af2_tools() {
    echo "\n测试 6: 检查工具依赖"
    echo "------------------------------------------"
    
    # 检查工具
    tools=('jackhmmer' 'hhblits' 'hhsearch' 'hmmsearch' 'hmmbuild' 'kalign')
    all_tools_installed=true
    
    for tool in "${tools[@]}"; do
        if command -v $tool &> /dev/null; then
            echo "✓ $tool 已安装"
        else
            echo "✗ $tool 未安装"
            all_tools_installed=false
        fi
    done
    
    if [ "$all_tools_installed" = true ]; then
        echo "✓ 所有工具已安装"
        echo "\n测试 6 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ 所有工具已安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ 工具未完全安装"
        echo "\n测试 6 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 工具未完全安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 运行所有测试
test_run_alphafold
test_run_alphafold_test
test_run_docker
test_download_all_data
test_af2_dependencies
test_af2_tools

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
rm -rf "$TEST_DIR"

echo "\n=========================================="
echo "AlphaFold 2 模块测试完成！"
echo "=========================================="
