#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 一键部署测试脚本"
echo "测试 alphafold.sh 脚本的部署功能"
echo "当前时间: $(date)"
echo "=========================================="

# 测试目录
TEST_DIR="test_deployment"
REPORT_FILE="test_deployment_report.txt"

# 创建测试目录
mkdir -p "$TEST_DIR"

# 初始化测试报告
echo "初始化测试报告..."
cat > "$REPORT_FILE" << EOF
==========================================
AlphaFold 一键部署测试报告
测试时间: $(date)
==========================================

EOF

# 测试 1: 检查 alphafold.sh 脚本
test_script() {
    echo "\n测试 1: 检查 alphafold.sh 脚本"
    echo "------------------------------------------"
    
    if [ -f "alphafold.sh" ]; then
        echo "✓ alphafold.sh 脚本存在"
        echo "✓ 脚本权限: $(ls -l alphafold.sh | awk '{print $1}')"
        
        # 检查脚本语法
        if bash -n alphafold.sh; then
            echo "✓ 脚本语法正确"
            echo "\n测试 1 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ 脚本存在" >> "$REPORT_FILE"
            echo "✓ 脚本语法正确" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ 脚本语法错误"
            echo "\n测试 1 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 脚本语法错误" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
    else
        echo "✗ alphafold.sh 脚本不存在"
        echo "\n测试 1 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ 脚本不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 2: 测试 Conda 环境配置
test_conda() {
    echo "\n测试 2: 测试 Conda 环境配置"
    echo "------------------------------------------"
    
    # 检查 Conda 是否安装
    if [ -d "$HOME/miniconda3" ]; then
        echo "✓ Conda 已安装: $HOME/miniconda3"
        
        # 检查 Conda 源配置
        source "$HOME/miniconda3/bin/activate"
        conda_channels=$(conda config --show channels)
        
        if echo "$conda_channels" | grep -q "mirrors.tuna.tsinghua.edu.cn"; then
            echo "✓ Conda 已配置清华源"
        else
            echo "✗ Conda 未配置清华源"
            return 1
        fi
        
        # 检查 Pip 源配置
        if [ -f "$HOME/.pip/pip.conf" ]; then
            echo "✓ Pip 配置文件存在"
            if grep -q "mirrors.aliyun.com" "$HOME/.pip/pip.conf"; then
                echo "✓ Pip 已配置阿里云源"
            else
                echo "✗ Pip 未配置阿里云源"
                return 1
            fi
        else
            echo "✗ Pip 配置文件不存在"
            return 1
        fi
        
        echo "\n测试 2 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ Conda 已安装" >> "$REPORT_FILE"
        echo "✓ Conda 已配置清华源" >> "$REPORT_FILE"
        echo "✓ Pip 已配置阿里云源" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ Conda 未安装"
        echo "\n测试 2 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ Conda 未安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 3: 测试 AlphaFold 2 环境
test_alphafold2() {
    echo "\n测试 3: 测试 AlphaFold 2 环境"
    echo "------------------------------------------"
    
    # 检查 AlphaFold 2 目录
    if [ -d "alphafold2" ]; then
        echo "✓ AlphaFold 2 目录存在"
    else
        echo "✗ AlphaFold 2 目录不存在"
        echo "\n测试 3 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ AlphaFold 2 目录不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 检查 Conda 环境
    if conda env list | grep -q "^af2 "; then
        echo "✓ AlphaFold 2 Conda 环境存在"
        
        # 激活环境并检查依赖
        source "$HOME/miniconda3/bin/activate" af2
        
        # 检查关键依赖
        required_packages=('numpy' 'jax' 'jaxlib' 'tensorflow' 'haiku')
        all_deps_installed=true
        
        for pkg in "${required_packages[@]}"; do
            if python -c "import $pkg" &> /dev/null; then
                echo "✓ $pkg 已安装"
            else
                echo "✗ $pkg 未安装"
                all_deps_installed=false
            fi
        done
        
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
        
        if [ "$all_deps_installed" = true ] && [ "$all_tools_installed" = true ]; then
            echo "✓ AlphaFold 2 环境完整"
            echo "\n测试 3 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ AlphaFold 2 目录存在" >> "$REPORT_FILE"
            echo "✓ Conda 环境存在" >> "$REPORT_FILE"
            echo "✓ 所有依赖已安装" >> "$REPORT_FILE"
            echo "✓ 所有工具已安装" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ AlphaFold 2 环境不完整"
            echo "\n测试 3 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 依赖或工具未完全安装" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        conda deactivate
    else
        echo "✗ AlphaFold 2 Conda 环境不存在"
        echo "\n测试 3 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ Conda 环境不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 4: 测试 AlphaFold 3 环境
test_alphafold3() {
    echo "\n测试 4: 测试 AlphaFold 3 环境"
    echo "------------------------------------------"
    
    # 检查 AlphaFold 3 目录
    if [ -d "alphafold3" ]; then
        echo "✓ AlphaFold 3 目录存在"
    else
        echo "✗ AlphaFold 3 目录不存在"
        echo "\n测试 4 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ AlphaFold 3 目录不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 检查 Conda 环境
    if conda env list | grep -q "^af3 "; then
        echo "✓ AlphaFold 3 Conda 环境存在"
        
        # 激活环境并检查依赖
        source "$HOME/miniconda3/bin/activate" af3
        
        # 检查关键依赖
        required_packages=('numpy' 'jax' 'jaxlib' 'tensorflow' 'haiku')
        all_deps_installed=true
        
        for pkg in "${required_packages[@]}"; do
            if python -c "import $pkg" &> /dev/null; then
                echo "✓ $pkg 已安装"
            else
                echo "✗ $pkg 未安装"
                all_deps_installed=false
            fi
        done
        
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
        
        if [ "$all_deps_installed" = true ] && [ "$all_tools_installed" = true ]; then
            echo "✓ AlphaFold 3 环境完整"
            echo "\n测试 4 成功" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✓ AlphaFold 3 目录存在" >> "$REPORT_FILE"
            echo "✓ Conda 环境存在" >> "$REPORT_FILE"
            echo "✓ 所有依赖已安装" >> "$REPORT_FILE"
            echo "✓ 所有工具已安装" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
        else
            echo "✗ AlphaFold 3 环境不完整"
            echo "\n测试 4 失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "✗ 依赖或工具未完全安装" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        conda deactivate
    else
        echo "✗ AlphaFold 3 Conda 环境不存在"
        echo "\n测试 4 失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✗ Conda 环境不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
}

# 测试 5: 测试 Docker 配置
test_docker() {
    echo "\n测试 5: 测试 Docker 配置"
    echo "------------------------------------------"
    
    # 检查 Docker 是否安装
    if command -v docker &> /dev/null; then
        echo "✓ Docker 已安装"
        
        # 检查 Docker 服务状态
        if systemctl is-active --quiet docker; then
            echo "✓ Docker 服务正在运行"
        else
            echo "⚠ Docker 服务未运行"
        fi
        
        # 检查 Docker 镜像加速
        docker_info=$(docker info 2>&1)
        if echo "$docker_info" | grep -q "Registry Mirrors"; then
            echo "✓ Docker 已配置镜像加速"
            echo "镜像源: $(echo "$docker_info" | grep -A 10 "Registry Mirrors" | grep -v "Registry Mirrors")"
        else
            echo "⚠ Docker 未配置镜像加速"
        fi
        
        echo "\n测试 5 成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ Docker 已安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "⚠ Docker 未安装"
        echo "\n测试 5 警告" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "⚠ Docker 未安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    fi
}

# 运行所有测试
test_script
test_conda
test_alphafold2
test_alphafold3
test_docker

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
echo "AlphaFold 一键部署测试完成！"
echo "=========================================="
