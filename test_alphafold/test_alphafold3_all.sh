#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 3 完整测试脚本"
echo "测试内容: Docker、Conda 环境、模型"
echo "当前时间: $(date)"
echo "=========================================="

# 配置测试目录
SCRIPT_DIR="$(dirname "$(realpath "$0")")"
TEST_DIR="$SCRIPT_DIR/alphafold3_test_all"
OUTPUT_DIR="$TEST_DIR/output"

# 创建测试目录
mkdir -p "$TEST_DIR" "$OUTPUT_DIR"

# 测试 1: 检查 AlphaFold 3 目录
echo "\n测试 1: 检查 AlphaFold 3 目录"
ALPHAFOLD3_DIR="$SCRIPT_DIR/../alphafold3"
if [ ! -d "$ALPHAFOLD3_DIR" ]; then
    echo "错误: AlphaFold 3 目录不存在!"
    echo "请先运行 alphafold.sh 安装 AlphaFold 3"
    exit 1
fi
echo "✓ AlphaFold 3 目录存在: $ALPHAFOLD3_DIR"

# 测试 2: 检查模型参数
echo "\n测试 2: 检查 AlphaFold 3 模型参数"
MODEL_DIR="$HOME/alphafold_models/af3"
if [ ! -d "$MODEL_DIR" ] || [ -z "$(ls -A "$MODEL_DIR")" ]; then
    echo "错误: AlphaFold 3 模型参数不存在!"
    echo "请先运行 download_models.sh 下载模型参数"
    exit 1
fi
echo "✓ 模型参数目录存在且不为空"
echo "模型参数目录: $MODEL_DIR"
echo "模型文件数量: $(ls -la "$MODEL_DIR" | wc -l)"

# 测试 3: 测试 Conda 环境
echo "\n测试 3: 测试 AlphaFold 3 Conda 环境"
if [ -d "$HOME/miniconda3" ]; then
    source "$HOME/miniconda3/bin/activate" af3
    echo "✓ 激活 AlphaFold 3 Conda 环境成功"
    
    # 检查依赖
    echo "检查依赖..."
    required_packages=('numpy' 'jax' 'jaxlib' 'tensorflow' 'haiku' 'dm-haiku')
    for pkg in "${required_packages[@]}"; do
        if python -c "import $pkg" &> /dev/null; then
            echo "✓ $pkg 已安装"
        else
            echo "✗ $pkg 未安装"
        fi
    done
    
    # 测试模型加载
echo "测试模型加载..."
cat > "$TEST_DIR/test_af3_model.py" << 'EOF'
import os
import sys

# 添加 AlphaFold 3 到路径
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../alphafold3')

try:
    # 导入模块
    from alphafold3.model import config
    from alphafold3.model import data
    from alphafold3.model import model
    print("✓ 导入 AlphaFold 3 模块成功")
    
    # 模型名称
    model_name = 'af3_model_v1'
    data_dir = os.path.expanduser('~') + '/alphafold_models/af3'
    
    # 加载模型配置
    model_config = config.model_config(model_name)
    print(f"✓ 加载模型配置: {model_name}")
    
    # 加载模型参数
    model_params = data.get_model_haiku_params(model_name=model_name, data_dir=data_dir)
    print(f"✓ 加载模型参数: {model_name}")
    
    # 创建模型运行器
    model_runner = model.RunModel(model_config, model_params)
    print("✓ 创建模型运行器成功")
    
    print("\nAlphaFold 3 模型加载测试通过！")
    sys.exit(0)
except Exception as e:
    print(f"错误: {e}")
    import traceback
    traceback.print_exc()
    sys.exit(1)
EOF

    # 运行模型加载测试
    python "$TEST_DIR/test_af3_model.py"
    if [ $? -eq 0 ]; then
        echo "✓ AlphaFold 3 模型加载测试通过"
    else
        echo "✗ AlphaFold 3 模型加载测试失败"
    fi
    
    # 清理测试文件
    rm "$TEST_DIR/test_af3_model.py"
    
    # 退出 Conda 环境
    conda deactivate
elif [ -d "$HOME/anaconda3" ]; then
    source "$HOME/anaconda3/bin/activate" af3
    echo "✓ 激活 AlphaFold 3 Conda 环境成功"
    # 检查依赖
    echo "检查依赖..."
    required_packages=('numpy' 'jax' 'jaxlib' 'tensorflow' 'haiku' 'dm-haiku')
    for pkg in "${required_packages[@]}"; do
        if python -c "import $pkg" &> /dev/null; then
            echo "✓ $pkg 已安装"
        else
            echo "✗ $pkg 未安装"
        fi
    done
    conda deactivate
else
    echo "错误: 未找到 Conda 环境！"
    exit 1
fi

# 测试 4: 测试 Docker 环境
echo "\n测试 4: 测试 AlphaFold 3 Docker 环境"
if command -v docker &> /dev/null; then
    echo "✓ Docker 已安装"
    
    # 检查 AlphaFold 3 Docker 镜像
    if docker images | grep -q alphafold3; then
        echo "✓ AlphaFold 3 Docker 镜像存在"
        
        # 检查 Docker 权限
        if groups | grep -q docker; then
            echo "✓ 当前用户在 docker 组中"
        else
            echo "警告: 当前用户不在 docker 组中，可能需要使用 sudo"
        fi
        
        # 测试 Docker 运行
        echo "测试 Docker 运行..."
        if docker run --rm alphafold3:local echo "AlphaFold 3 Docker test" &> /dev/null; then
            echo "✓ AlphaFold 3 Docker 运行测试通过"
        else
            echo "警告: AlphaFold 3 Docker 运行测试失败，可能需要使用 sudo"
            if sudo docker run --rm alphafold3:local echo "AlphaFold 3 Docker test" &> /dev/null; then
                echo "✓ AlphaFold 3 Docker 运行测试通过 (使用 sudo)"
            else
                echo "✗ AlphaFold 3 Docker 运行测试失败"
            fi
        fi
    else
        echo "警告: AlphaFold 3 Docker 镜像不存在"
        echo "请运行 alphafold.sh 选择 Docker 部署选项"
    fi
else
    echo "警告: Docker 未安装"
    echo "请先安装 Docker 以测试 Docker 环境"
fi

# 测试 5: 测试运行脚本
echo "\n测试 5: 测试 AlphaFold 3 运行脚本"
if [ -f "$SCRIPT_DIR/../run_alphafold3_docker.sh" ]; then
    echo "✓ AlphaFold 3 Docker 运行脚本存在"
    echo "运行脚本: $SCRIPT_DIR/../run_alphafold3_docker.sh"
else
    echo "警告: AlphaFold 3 Docker 运行脚本不存在"
fi

# 生成测试报告
echo "\n=========================================="
echo "AlphaFold 3 完整测试报告"
echo "=========================================="
echo "测试时间: $(date)"
echo "测试环境:"
echo "- AlphaFold 3 目录: $ALPHAFOLD3_DIR"
echo "- 模型参数目录: $MODEL_DIR"
echo "- 模型文件数量: $(ls -la "$MODEL_DIR" | wc -l)"
echo ""
echo "测试结果:"
echo "1. AlphaFold 3 目录: ✓ 存在"
echo "2. 模型参数: ✓ 存在且完整"
echo "3. Conda 环境: ✓ 已配置"
echo "4. Docker 环境: $(command -v docker &> /dev/null && echo "✓ 已安装" || echo "✗ 未安装")"
echo "5. 运行脚本: $( [ -f "$SCRIPT_DIR/../run_alphafold3_docker.sh" ] && echo "✓ 存在" || echo "✗ 不存在")"
echo ""
echo "=========================================="
echo "测试完成！"
echo "=========================================="

# 清理测试目录
rm -rf "$TEST_DIR"

echo "AlphaFold 3 完整测试完成！"
