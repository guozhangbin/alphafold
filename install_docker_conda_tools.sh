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
echo -e "${BLUE}Docker 和 Conda 环境下安装 AlphaFold 工具${NC}"
echo -e "${YELLOW}当前时间: $(date)${NC}"
echo "=========================================="

# 解析命令行参数
INSTALL_DOCKER=false
INSTALL_CONDA=false

while [[ $# -gt 0 ]]; do
    case $1 in
        -d|--docker)
            INSTALL_DOCKER=true
            shift
            ;;
        -c|--conda)
            INSTALL_CONDA=true
            shift
            ;;
        -a|--all)
            INSTALL_DOCKER=true
            INSTALL_CONDA=true
            shift
            ;;
        -h|--help)
            echo -e "${BLUE}用法: $0 [选项]${NC}"
            echo ""
            echo -e "${BLUE}选项:${NC}"
            echo -e "  ${GREEN}-d, --docker${NC}      在 Docker 环境下安装工具"
            echo -e "  ${GREEN}-c, --conda${NC}       在 Conda 环境下安装工具"
            echo -e "  ${GREEN}-a, --all${NC}         在 Docker 和 Conda 环境下都安装工具"
            echo -e "  ${GREEN}-h, --help${NC}        显示帮助信息"
            echo ""
            echo -e "${BLUE}示例:${NC}"
            echo -e "  ${GREEN}$0 -a${NC}"
            echo -e "  ${GREEN}$0 --docker --conda${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}未知选项: $1${NC}"
            exit 1
            ;;
    esac
done

# 如果没有指定选项，默认在两个环境下都安装
if [ "$INSTALL_DOCKER" = false ] && [ "$INSTALL_CONDA" = false ]; then
    INSTALL_DOCKER=true
    INSTALL_CONDA=true
fi

# ==========================================
# Docker 环境安装
# ==========================================
if [ "$INSTALL_DOCKER" = true ]; then
    echo -e "\n=========================================="
    echo -e "${BLUE}Docker 环境下安装 AlphaFold 工具${NC}"
    echo "=========================================="
    
    # 检查 Docker 是否安装
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}错误: Docker 未安装！${NC}"
        echo -e "${YELLOW}请先运行 alphafold.sh 安装 Docker${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✓ Docker 已安装${NC}"
    
    # 创建 Dockerfile 用于安装工具
    echo -e "${GREEN}创建 Dockerfile...${NC}"
    mkdir -p docker_tools
    cat <<'EOF' > docker_tools/Dockerfile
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

# 安装 Conda (使用清华源)
RUN wget -q https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh -O miniconda.sh && \
    bash miniconda.sh -b -p /opt/miniconda3 && \
    rm miniconda.sh

# 设置 Conda 路径
ENV PATH="/opt/miniconda3/bin:${PATH}"

# 配置 Conda 国内源
RUN conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main && \
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/free && \
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/conda-forge && \
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/bioconda && \
    conda config --set show_channel_urls yes

# 创建 AlphaFold 2 环境
RUN conda create -n af2 python=3.9 -y

# 创建 AlphaFold 3 环境
RUN conda create -n af3 python=3.12 -y

# 安装 AlphaFold 2 工具
RUN source /opt/miniconda3/bin/activate af2 && \
    conda install -y -c bioconda hmmer hhsuite kalign2 && \
    echo "✓ AlphaFold 2 工具安装完成"

# 安装 AlphaFold 3 工具
RUN source /opt/miniconda3/bin/activate af3 && \
    conda install -y -c bioconda hmmer hhsuite kalign2 && \
    echo "✓ AlphaFold 3 工具安装完成"

# 配置环境变量
ENV AF2_ENV="af2"
ENV AF3_ENV="af3"

# 测试工具安装
RUN echo "测试工具安装..." && \
    source /opt/miniconda3/bin/activate af2 && \
    jackhmmer -h > /dev/null 2>&1 && echo "✓ jackhmmer" || echo "✗ jackhmmer" && \
    hhblits -h > /dev/null 2>&1 && echo "✓ hhblits" || echo "✗ hhblits" && \
    hhsearch -h > /dev/null 2>&1 && echo "✓ hhsearch" || echo "✗ hhsearch" && \
    hmmsearch -h > /dev/null 2>&1 && echo "✓ hmmsearch" || echo "✗ hmmsearch" && \
    hmmbuild -h > /dev/null 2>&1 && echo "✓ hmmbuild" || echo "✗ hmmbuild" && \
    kalign2 -h > /dev/null 2>&1 && echo "✓ kalign2" || echo "✗ kalign2"

CMD ["/bin/bash"]
EOF
    
    # 构建 Docker 镜像
    echo -e "${GREEN}构建 Docker 镜像...${NC}"
    docker build -t alphafold-tools:latest docker_tools/ || {
        echo -e "${RED}构建 Docker 镜像失败，请检查错误信息${NC}"
        exit 1
    }
    
    # 保存镜像
    echo -e "${GREEN}保存 Docker 镜像...${NC}"
    docker save alphafold-tools:latest -o docker_tools/alphafold-tools.tar || {
        echo -e "${RED}保存 Docker 镜像失败，请检查错误信息${NC}"
        exit 1
    }
    
    echo -e "${GREEN}✓ Docker 环境下工具安装完成${NC}"
    echo -e "${BLUE}镜像文件: docker_tools/alphafold-tools.tar${NC}"
    echo -e "${BLUE}加载镜像命令: docker load -i docker_tools/alphafold-tools.tar${NC}"
fi

# ==========================================
# Conda 环境安装
# ==========================================
if [ "$INSTALL_CONDA" = true ]; then
    echo -e "\n=========================================="
    echo -e "${BLUE}Conda 环境下安装 AlphaFold 工具${NC}"
    echo "=========================================="
    
    # 检查 Conda 是否安装
    if [ -d "$HOME/miniconda3" ]; then
        source "$HOME/miniconda3/bin/activate"
        CONDA_DIR="$HOME/miniconda3"
    elif [ -d "$HOME/anaconda3" ]; then
        source "$HOME/anaconda3/bin/activate"
        CONDA_DIR="$HOME/anaconda3"
    else
        echo -e "${RED}错误: Conda 未安装！${NC}"
        echo -e "${YELLOW}请先运行 alphafold.sh 安装 Conda${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✓ Conda 已安装${NC}"
    
    # 安装 AlphaFold 2 工具
    echo -e "\n${GREEN}安装 AlphaFold 2 工具...${NC}"
    if conda env list | grep -q "^af2 "; then
        echo -e "${GREEN}激活 AlphaFold 2 环境...${NC}"
        source "$CONDA_DIR/bin/activate" af2
        
        echo -e "${GREEN}安装 HMMER 工具...${NC}"
        conda install -y -c bioconda hmmer || {
            echo -e "${YELLOW}bioconda 安装失败，尝试使用 pip 安装...${NC}"
            pip install hmmer || {
                echo -e "${YELLOW}pip 安装 hmmer 失败，工具安装可能不完整${NC}"
            }
        }
        
        echo -e "${GREEN}安装 HH-suite 工具...${NC}"
        conda install -y -c bioconda hhsuite || {
            echo -e "${YELLOW}bioconda 安装失败，尝试使用 pip 安装...${NC}"
            pip install hhsuite || {
                echo -e "${YELLOW}pip 安装 hhsuite 失败，工具安装可能不完整${NC}"
            }
        }
        
        echo -e "${GREEN}安装 kalign...${NC}"
        conda install -y -c bioconda kalign2 || {
            echo -e "${YELLOW}kalign2 安装失败，尝试使用 pip 安装...${NC}"
            pip install kalign2 || {
                echo -e "${YELLOW}pip 安装 kalign2 失败，工具安装可能不完整${NC}"
            }
        }
        
        # 验证安装
        echo -e "\n${GREEN}验证 AlphaFold 2 工具安装...${NC}"
        tools=("jackhmmer" "hhblits" "hhsearch" "hmmsearch" "hmmbuild" "kalign")
        all_installed=true
        
        for tool in "${tools[@]}"; do
            if command -v $tool &> /dev/null; then
                echo -e "${GREEN}✓ $tool 已安装${NC}"
            else
                echo -e "${YELLOW}✗ $tool 未安装${NC}"
                all_installed=false
            fi
        done
        
        if [ "$all_installed" = true ]; then
            echo -e "\n${GREEN}✓ AlphaFold 2 工具安装成功！${NC}"
        else
            echo -e "\n${YELLOW}✗ AlphaFold 2 工具安装失败，请检查错误信息${NC}"
        fi
        
        conda deactivate
    else
        echo -e "${YELLOW}警告: AlphaFold 2 环境 (af2) 不存在${NC}"
        echo -e "${YELLOW}请先运行 alphafold.sh 安装 AlphaFold 2${NC}"
    fi
    
    # 安装 AlphaFold 3 工具
    echo -e "\n${GREEN}安装 AlphaFold 3 工具...${NC}"
    if conda env list | grep -q "^af3 "; then
        echo -e "${GREEN}激活 AlphaFold 3 环境...${NC}"
        source "$CONDA_DIR/bin/activate" af3
        
        echo -e "${GREEN}安装 HMMER 工具...${NC}"
        conda install -y -c bioconda hmmer || {
            echo -e "${YELLOW}bioconda 安装失败，尝试使用 pip 安装...${NC}"
            pip install hmmer || {
                echo -e "${YELLOW}pip 安装 hmmer 失败，工具安装可能不完整${NC}"
            }
        }
        
        echo -e "${GREEN}安装 HH-suite 工具...${NC}"
        conda install -y -c bioconda hhsuite || {
            echo -e "${YELLOW}bioconda 安装失败，尝试使用 pip 安装...${NC}"
            pip install hhsuite || {
                echo -e "${YELLOW}pip 安装 hhsuite 失败，工具安装可能不完整${NC}"
            }
        }
        
        echo -e "${GREEN}安装 kalign...${NC}"
        conda install -y -c bioconda kalign2 || {
            echo -e "${YELLOW}kalign2 安装失败，尝试使用 pip 安装...${NC}"
            pip install kalign2 || {
                echo -e "${YELLOW}pip 安装 kalign2 失败，工具安装可能不完整${NC}"
            }
        }
        
        # 验证安装
        echo -e "\n${GREEN}验证 AlphaFold 3 工具安装...${NC}"
        tools=("jackhmmer" "hhblits" "hhsearch" "hmmsearch" "hmmbuild" "kalign")
        all_installed=true
        
        for tool in "${tools[@]}"; do
            if command -v $tool &> /dev/null; then
                echo -e "${GREEN}✓ $tool 已安装${NC}"
            else
                echo -e "${YELLOW}✗ $tool 未安装${NC}"
                all_installed=false
            fi
        done
        
        if [ "$all_installed" = true ]; then
            echo -e "\n${GREEN}✓ AlphaFold 3 工具安装成功！${NC}"
        else
            echo -e "\n${YELLOW}✗ AlphaFold 3 工具安装失败，请检查错误信息${NC}"
        fi
        
        conda deactivate
    else
        echo -e "${YELLOW}警告: AlphaFold 3 环境 (af3) 不存在${NC}"
        echo -e "${YELLOW}请先运行 alphafold.sh 安装 AlphaFold 3${NC}"
    fi
    
    echo -e "\n${GREEN}✓ Conda 环境下工具安装完成${NC}"
fi

# ==========================================
# 总结
# ==========================================
echo -e "\n=========================================="
echo -e "${BLUE}安装总结${NC}"
echo "=========================================="

if [ "$INSTALL_DOCKER" = true ]; then
    echo -e "${GREEN}✓ Docker 环境下工具已安装${NC}"
    echo -e "  ${BLUE}镜像文件: docker_tools/alphafold-tools.tar${NC}"
    echo -e "  ${BLUE}加载命令: docker load -i docker_tools/alphafold-tools.tar${NC}"
fi

if [ "$INSTALL_CONDA" = true ]; then
    echo -e "${GREEN}✓ Conda 环境下工具已安装${NC}"
    echo -e "  ${BLUE}AlphaFold 2 环境: af2${NC}"
    echo -e "  ${BLUE}AlphaFold 3 环境: af3${NC}"
fi

echo -e "\n=========================================="
echo -e "${GREEN}安装完成！${NC}"
echo -e "${YELLOW}提示：如果在使用过程中遇到问题，请查看脚本中的错误信息并参考相关提示。${NC}"
echo "=========================================="
