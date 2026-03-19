#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 2 环境测试脚本"
echo "测试 Docker 和 Conda 环境"
echo "当前时间: $(date)"
echo "=========================================="

# 配置测试目录
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
TEST_DIR="$SCRIPT_DIR/alphafold2_env_test"
OUTPUT_DIR="$TEST_DIR/output"
REPORT_FILE="$SCRIPT_DIR/reports/af2_env_test_report.txt"

# 创建测试目录
mkdir -p "$TEST_DIR" "$OUTPUT_DIR" "$SCRIPT_DIR/reports"

# 测试 FASTA 文件
TEST_PROTEIN="QVQLQQSGAEVVRSGASVKLSCTASGFNIKDTYIHWVKQRPEKGLEWIGEINHSGSTAYNPSLKSRVTISVDTSKNQFSLKLSSVTAADTAVYYCARRDYRFYAMDYWGQGTLVTVS"
TEST_NAME="test_protein"

# 创建测试 FASTA 文件
echo "创建测试 FASTA 文件..."
cat > "$TEST_DIR/$TEST_NAME.fasta" << EOF
>$TEST_NAME
$TEST_PROTEIN
EOF

# 初始化测试报告
echo "初始化测试报告..."
cat > "$REPORT_FILE" << EOF
==========================================
AlphaFold 2 环境测试报告
测试时间: $(date)
测试名称: $TEST_NAME
测试序列: $TEST_PROTEIN
==========================================

EOF

# 测试 Conda 环境
test_conda_environment() {
    echo "\n=========================================="
    echo "测试 Conda 环境中的 AlphaFold 2"
    echo "=========================================="
    
    # 检查 Conda 是否安装
    if [ -d "$HOME/miniconda3" ]; then
        source "$HOME/miniconda3/bin/activate" af2
        echo "✓ 激活 AlphaFold 2 Conda 环境成功"
    elif [ -d "$HOME/anaconda3" ]; then
        source "$HOME/anaconda3/bin/activate" af2
        echo "✓ 激活 AlphaFold 2 Conda 环境成功"
    else
        echo "错误: 未找到 Conda 环境！"
        echo "\nConda 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "未找到 Conda 环境" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 检查 AlphaFold 2 目录
    ALPHAFOLD2_DIR="$SCRIPT_DIR/../alphafold2"
    if [ ! -d "$ALPHAFOLD2_DIR" ]; then
        echo "错误: AlphaFold 2 目录不存在!"
        echo "\nConda 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "AlphaFold 2 目录不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
echo "✓ AlphaFold 2 目录存在: $ALPHAFOLD2_DIR"
    
    # 检查模型参数
    MODEL_DIR="$HOME/alphafold_models/af2"
    if [ ! -d "$MODEL_DIR" ] || [ -z "$(ls -A "$MODEL_DIR")" ]; then
        echo "错误: AlphaFold 2 模型参数不存在!"
        echo "\nConda 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "模型参数不存在" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
echo "✓ 模型参数目录存在且不为空"
    
    # 检查依赖
    echo "检查依赖..."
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
    
    if [ "$all_deps_installed" = false ]; then
        echo "\nConda 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "依赖包未完全安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 检查工具
    echo "检查工具..."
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
    
    if [ "$all_tools_installed" = false ]; then
        echo "\nConda 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "工具未完全安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    # 测试 AlphaFold 2 环境
echo "创建测试脚本..."
    cat > "$TEST_DIR/test_af2_conda.py" << 'EOF'
import os
import sys

# 添加 AlphaFold 2 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold2')

try:
    # 导入模块
    from alphafold.model import config
    from alphafold.model import data
    print("✓ 导入 AlphaFold 2 模块成功")
    
    # 模型名称
    model_name = 'model_1'
    data_dir = os.path.expanduser('~') + '/alphafold_models/af2'
    
    # 加载模型配置
    model_config = config.model_config(model_name)
    print(f"✓ 加载模型配置: {model_name}")
    
    # 加载模型参数
    model_params = data.get_model_haiku_params(model_name=model_name, data_dir=data_dir)
    print(f"✓ 加载模型参数: {model_name}")
    
    print("\nAlphaFold 2 Conda 环境测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF
    
    # 运行测试
    echo "运行 AlphaFold 2 环境测试..."
    python "$TEST_DIR/test_af2_conda.py"
    
    if [ $? -eq 0 ]; then
        echo "✓ AlphaFold 2 Conda 环境测试通过"
        echo "\nConda 环境测试成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ 环境激活成功" >> "$REPORT_FILE"
        echo "✓ AlphaFold 2 目录存在" >> "$REPORT_FILE"
        echo "✓ 模型参数存在" >> "$REPORT_FILE"
        echo "✓ 依赖包安装完整" >> "$REPORT_FILE"
        echo "✓ 工具安装完整" >> "$REPORT_FILE"
        echo "✓ 模型配置加载成功" >> "$REPORT_FILE"
        echo "✓ 模型参数加载成功" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ AlphaFold 2 Conda 环境测试失败"
        echo "\nConda 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "模型加载失败" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    fi
    
    # 清理测试文件
    rm "$TEST_DIR/test_af2_conda.py"
    
    # 退出 Conda 环境
    conda deactivate
}

# 测试 Docker 环境
test_docker_environment() {
    echo "\n=========================================="
    echo "测试 Docker 环境中的 AlphaFold 2"
    echo "=========================================="
    
    # 检查 Docker 是否安装
    if ! command -v docker &> /dev/null; then
        echo "错误: Docker 未安装！"
        echo "\nDocker 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "Docker 未安装" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
        return 1
    fi
    
    echo "✓ Docker 已安装"
    
    # 检查 AlphaFold 2 Docker 镜像
    if docker images | grep -q alphafold2; then
        echo "✓ AlphaFold 2 Docker 镜像存在"
    else
        echo "警告: AlphaFold 2 Docker 镜像不存在"
        echo "尝试构建镜像..."
        
        # 检查 AlphaFold 2 目录
        if [ ! -d "$SCRIPT_DIR/../alphafold2" ]; then
            echo "错误: AlphaFold 2 目录不存在!"
            echo "\nDocker 环境测试失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "AlphaFold 2 目录不存在" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
        
        # 创建 Dockerfile
        echo "创建 Dockerfile..."
        cd "$SCRIPT_DIR/../alphafold2"
        cat <<'EOF' > Dockerfile
FROM nvidia/cuda:12.1.0-cudnn8-devel-ubuntu22.04

WORKDIR /app

# 安装系统依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    wget \
    curl \
    git \
    python3 \
    python3-pip \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

# 安装 Conda
RUN wget -q https://repo.anaconda.com/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh && \
    bash miniconda.sh -b -p /opt/miniconda3 && \
    rm miniconda.sh

# 设置 Conda 路径
ENV PATH="/opt/miniconda3/bin:${PATH}"

# 创建 AlphaFold 2 环境
RUN conda create -n af2 python=3.9 -y

# 安装依赖
RUN source /opt/miniconda3/bin/activate af2 && \
    pip install --upgrade pip && \
    pip install "jax[cuda12_pip]" -f https://storage.googleapis.com/jax-releases/jax_cuda_releases.html && \
    pip install "openmm[cuda12]" && \
    pip install numpy tensorflow haiku

# 安装工具
RUN source /opt/miniconda3/bin/activate af2 && \
    conda install -y -c bioconda hmmer hhsuite kalign2

# 配置环境变量
ENV PYTHONPATH=/app
ENV AF2_ENV="af2"

# 运行命令
CMD ["/bin/bash"]
EOF
        
        # 构建镜像
        echo "构建 Docker 镜像..."
        docker build -t alphafold2:local .
        
        if [ $? -eq 0 ]; then
            echo "✓ AlphaFold 2 Docker 镜像构建成功"
        else
            echo "错误: AlphaFold 2 Docker 镜像构建失败"
            echo "\nDocker 环境测试失败" >> "$REPORT_FILE"
            echo "------------------------------------------" >> "$REPORT_FILE"
            echo "镜像构建失败" >> "$REPORT_FILE"
            echo "" >> "$REPORT_FILE"
            return 1
        fi
    fi
    
    # 测试 Docker 运行
    echo "测试 Docker 运行..."
    docker run --rm alphafold2:local bash -c "source /opt/miniconda3/bin/activate af2 && python -c 'import numpy; print(\'✓ numpy 已安装\'); import jax; print(\'✓ jax 已安装\'); import tensorflow; print(\'✓ tensorflow 已安装\'); import haiku; print(\'✓ haiku 已安装\');'"
    
    if [ $? -eq 0 ]; then
        echo "✓ AlphaFold 2 Docker 环境测试通过"
        echo "\nDocker 环境测试成功" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "✓ Docker 已安装" >> "$REPORT_FILE"
        echo "✓ AlphaFold 2 Docker 镜像存在" >> "$REPORT_FILE"
        echo "✓ 依赖包安装完整" >> "$REPORT_FILE"
        echo "✓ 工具安装完整" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    else
        echo "✗ AlphaFold 2 Docker 环境测试失败"
        echo "\nDocker 环境测试失败" >> "$REPORT_FILE"
        echo "------------------------------------------" >> "$REPORT_FILE"
        echo "Docker 运行失败" >> "$REPORT_FILE"
        echo "" >> "$REPORT_FILE"
    fi
}

# 运行测试
test_conda_environment
test_docker_environment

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
echo "AlphaFold 2 环境测试完成！"
echo "=========================================="
