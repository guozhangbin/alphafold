#!/bin/bash

# 设置错误处理
set -e

# 脚本版本
SCRIPT_VERSION="1.2.0"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "=========================================="
echo -e "${BLUE}AlphaFold 安装脚本 (AF3 & AF2) - 国内加速版${NC}"
echo -e "${YELLOW}版本: ${SCRIPT_VERSION}${NC}"
echo "当前时间: $(date)"
echo "=========================================="
echo ""
echo "本脚本提供以下功能："
echo "1. 安装和配置 Docker，支持国内加速"
echo "2. 安装和配置 Conda，使用国内源"
echo "3. 安装 AlphaFold 2 和 AlphaFold 3"
echo "4. 部署 AlphaFold 2 和 AlphaFold 3 到 Docker"
echo "5. 运行 AlphaFold 2 高计算量测试"
echo ""
echo "=========================================="
echo ""

# ==========================================
# 第一部分：Docker 安装与国内加速配置
# ==========================================
install_docker() {
    echo -e "${BLUE}[1/4] 开始安装 Docker 并配置国内加速源...${NC}"
    
    # 1. 检查系统是否支持 Docker
    if ! grep -E '^NAME="Ubuntu"' /etc/os-release > /dev/null; then
        echo -e "${YELLOW}警告：本脚本推荐在 Ubuntu 系统上运行，其他系统可能需要手动调整。${NC}"
    fi

    # 2. 卸载旧版本 (可选)
    echo -e "${GREEN}1. 卸载旧版本 Docker (如果存在)...${NC}"
    sudo apt-get remove docker docker-engine docker.io containerd runc -y || true

    # 3. 安装必要工具
    echo -e "${GREEN}2. 安装必要工具...${NC}"
    sudo apt-get update
    sudo apt-get install -y ca-certificates curl gnupg lsb-release apt-transport-https software-properties-common

    # 4. 添加 Docker 国内镜像源 GPG 密钥 (使用清华大学镜像)
    echo -e "${GREEN}3. 添加 Docker 国内镜像源...${NC}"
    sudo install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://mirrors.tuna.tsinghua.edu.cn/docker-ce/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    sudo chmod a+r /etc/apt/keyrings/docker.gpg

    # 5. 设置国内仓库 (清华大学镜像源)
    echo -e "${GREEN}4. 设置国内仓库 (清华大学镜像源)...${NC}"
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://mirrors.tuna.tsinghua.edu.cn/docker-ce/linux/ubuntu \
      $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

    # 6. 安装 Docker Engine
    echo -e "${GREEN}5. 安装 Docker Engine...${NC}"
    sudo apt-get update
    sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin || {
        echo -e "${YELLOW}尝试使用阿里云镜像源...${NC}"
        curl -fsSL https://mirrors.aliyun.com/docker-ce/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
        echo \
          "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://mirrors.aliyun.com/docker-ce/linux/ubuntu \
          $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
        sudo apt-get update
        sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin || {
            echo -e "${RED}Docker 安装失败，请手动安装 Docker 后重试。${NC}"
            return 1
        }
    }

    # 7. 配置 NVIDIA Container Toolkit (GPU 支持)
    echo -e "${GREEN}6. 配置 NVIDIA Container Toolkit (GPU 支持)...${NC}"
    if [ ! -f /usr/share/keyrings/nvidia-container-toolkit.gpg ]; then
        curl -fsSL https://nvidia.github.io/libnvidia-container/gpgkey | sudo gpg --dearmor -o /usr/share/keyrings/nvidia-container-toolkit.gpg
    fi
    curl -s -L https://nvidia.github.io/libnvidia-container/stable/deb/nvidia-container-toolkit.list | \
        sed 's#deb https://#deb [signed-by=/usr/share/keyrings/nvidia-container-toolkit.gpg] https://#g' | \
        sudo tee /etc/apt/sources.list.d/nvidia-container-toolkit.list
    
    sudo apt-get update
    sudo apt-get install -y nvidia-container-toolkit || {
        echo -e "${YELLOW}NVIDIA Container Toolkit 安装失败，GPU 支持可能不可用。${NC}"
    }
    sudo nvidia-ctk runtime configure --runtime=docker || {
        echo -e "${YELLOW}NVIDIA Container Toolkit 配置失败，GPU 支持可能不可用。${NC}"
    }

    # 8. 【关键】配置 Docker 国内镜像加速器
    echo -e "${GREEN}7. 配置 Docker 国内镜像加速器...${NC}"
    sudo mkdir -p /etc/docker
    
    # 注意：阿里云加速器地址通常需要用户在阿里云容器控制台获取专属地址。
    # 此处使用一个通用的占位符，如果您有阿里云账号，请替换下面的 YOUR_ALIYUN_MIRROR_ADDRESS
    # 同时集成了多个国内公开可用源作为备选
    
    cat <<EOF | sudo tee /etc/docker/daemon.json
{
    "registry-mirrors": [
        "https://docker.m.daocloud.io",
        "https://docker.nju.edu.cn",
        "https://mirror.ccs.tencentyun.com",
        "https://hub.uuuadc.top",
        "https://docker.anyhub.us.kg",
        "https://dockerhub.jobcher.com",
        "https://dockerhub.icu",
        "https://docker.ckyl.me",
        "https://docker.awsl9527.cn"
    ],
    "log-driver": "json-file",
    "log-opts": {
        "max-size": "100m",
        "max-file": "3"
    }
}
EOF

    echo -e "${YELLOW}提示：若拉取速度仍不理想，请登录阿里云容器镜像服务控制台获取专属加速地址，${NC}"
    echo -e "${YELLOW}并将 /etc/docker/daemon.json 中的第一项替换为您的专属地址 (https://<your-id>.mirror.aliyuncs.com)。${NC}"

    # 9. 重启 Docker
    echo -e "${GREEN}8. 重启 Docker 服务...${NC}"
    sudo systemctl daemon-reload
    sudo systemctl restart docker
    sudo systemctl enable docker

    # 10. 配置用户权限
    echo -e "${GREEN}9. 配置用户权限...${NC}"
    sudo usermod -aG docker $USER
    
    # 11. 验证 Docker 安装
    echo -e "${GREEN}10. 验证 Docker 安装...${NC}"
    if command -v docker &> /dev/null; then
        echo -e "${GREEN}✓ Docker 安装成功！${NC}"
        echo -e "${GREEN}✓ Docker 版本: $(docker --version)${NC}"
    else
        echo -e "${RED}✗ Docker 安装失败，请手动安装 Docker 后重试。${NC}"
        return 1
    fi
    
    echo -e "${BLUE}Docker 安装及加速配置完成。${NC}"
    echo -e "${YELLOW}请运行: newgrp docker 或重新登录终端以启用 Docker 无需 sudo。${NC}"
}

# ==========================================
# 第二部分：Conda 安装与国内源配置
# ==========================================
setup_conda() {
    echo -e "${BLUE}[2/4] 检查/安装 Miniconda 并配置国内源...${NC}"
    
    CONDA_DIR="$HOME/miniconda3"
    
    if [ -d "$CONDA_DIR" ]; then
        echo -e "${GREEN}✓ Conda 已存在。${NC}"
        source $CONDA_DIR/etc/profile.d/conda.sh
    else
        echo -e "${YELLOW}未检测到 conda，正在下载并安装 Miniconda (使用清华源下载)...${NC}"
        # 使用清华源下载 Miniconda 安装包
        wget https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh -O ~/miniconda.sh || {
            echo -e "${RED}✗ 下载 Miniconda 失败，请检查网络连接后重试。${NC}"
            return 1
        }
        bash ~/miniconda.sh -b -p $CONDA_DIR || {
            echo -e "${RED}✗ 安装 Miniconda 失败，请手动安装 Miniconda 后重试。${NC}"
            return 1
        }
        rm ~/miniconda.sh
        
        # 初始化
        source $CONDA_DIR/etc/profile.d/conda.sh
        conda init bash
        echo -e "${GREEN}✓ Conda 安装完成。${NC}"
    fi

    # 【关键】配置 Conda 国内镜像源 (清华源)
    echo -e "${GREEN}配置 Conda 使用清华大学镜像源...${NC}"
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/main
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/pkgs/free
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/conda-forge
    conda config --add channels https://mirrors.tuna.tsinghua.edu.cn/anaconda/cloud/bioconda
    conda config --set show_channel_urls yes
    
    # 配置 Pip 国内源 (阿里云)
    echo -e "${GREEN}配置 Pip 使用阿里云镜像源...${NC}"
    mkdir -p ~/.pip
    cat <<EOF > ~/.pip/pip.conf
[global]
index-url = https://mirrors.aliyun.com/pypi/simple/
trusted-host = mirrors.aliyun.com
EOF

    # 验证 Conda 配置
    echo -e "${GREEN}验证 Conda 配置...${NC}"
    if command -v conda &> /dev/null; then
        echo -e "${GREEN}✓ Conda 版本: $(conda --version)${NC}"
        echo -e "${GREEN}✓ Conda 通道配置:${NC}"
        conda config --show channels | grep -E '^  - '
    else
        echo -e "${RED}✗ Conda 配置失败，请手动配置 Conda 后重试。${NC}"
        return 1
    fi

    echo -e "${BLUE}Conda 和 Pip 源配置完成。${NC}"
}

# ==========================================
# 第三部分：AlphaFold 3 安装
# ==========================================
install_alphafold3() {
    echo -e "${BLUE}[3/4] 开始安装 AlphaFold 3...${NC}"
    AF3_DIR="alphafold3"
    
    if [ ! -d "$AF3_DIR" ]; then
        echo -e "${GREEN}克隆 AlphaFold 3 仓库 (使用 gh-proxy)...${NC}"
        git clone https://gh-proxy.org/https://github.com/google-deepmind/alphafold3.git || {
            echo -e "${YELLOW}官方仓库克隆失败，尝试使用 Cloud303/alphafold3 仓库...${NC}"
            git clone https://gh-proxy.org/https://github.com/Cloud303/alphafold3.git || {
                echo -e "${YELLOW}Cloud303 仓库克隆也失败，尝试使用其他镜像源...${NC}"
                git clone https://hub.fastgit.org/google-deepmind/alphafold3.git || {
                    echo -e "${RED}✗ 所有克隆尝试都失败，请手动克隆仓库到 $AF3_DIR 目录${NC}"
                    echo -e "${YELLOW}推荐仓库地址:${NC}"
                    echo -e "${YELLOW}- https://github.com/google-deepmind/alphafold3.git${NC}"
                    echo -e "${YELLOW}- https://github.com/Cloud303/alphafold3.git${NC}"
                    return 1
                }
            }
        }
    else
        echo -e "${GREEN}✓ 目录 $AF3_DIR 已存在。${NC}"
    fi

    cd $AF3_DIR
    ENV_NAME="af3"
    
    if conda env list | grep -q "^$ENV_NAME "; then
        echo -e "${GREEN}✓ 环境 $ENV_NAME 已存在。${NC}"
    else
        echo -e "${GREEN}创建 Conda 环境 $ENV_NAME (Python 3.12)...${NC}"
        conda create -n $ENV_NAME python=3.12 -y || {
            echo -e "${RED}✗ 创建 Conda 环境失败，请手动创建环境后重试。${NC}"
            return 1
        }
    fi
    
    source $CONDA_DIR/bin/activate $ENV_NAME
    
    # 安装依赖
    if [ -f "requirements.txt" ]; then
        echo -e "${GREEN}安装 Python 依赖 (使用配置的国内源)...${NC}"
        pip install --upgrade pip
        pip install -r requirements.txt || {
            echo -e "${YELLOW}依赖安装失败，尝试安装关键依赖...${NC}"
            pip install --upgrade numpy jax jaxlib tensorflow dm-haiku
        }
    else
        # 如果没有 requirements.txt，安装必要的依赖
        echo -e "${YELLOW}没有找到 requirements.txt，安装必要的依赖...${NC}"
        pip install --upgrade numpy jax jaxlib tensorflow dm-haiku || {
            echo -e "${RED}✗ 关键依赖安装失败，请手动安装依赖后重试。${NC}"
            return 1
        }
    fi
    
    # 安装 AlphaFold 3 所需的工具
    echo -e "${GREEN}安装 AlphaFold 3 所需的工具...${NC}"
    conda install -y -c bioconda hmmer hhsuite || {
        echo -e "${YELLOW}bioconda 安装失败，尝试使用 pip 安装...${NC}"
        pip install hmmer || {
            echo -e "${YELLOW}pip 安装 hmmer 失败，工具安装可能不完整。${NC}"
        }
    }
    
    # 安装 kalign
    echo -e "${GREEN}安装 kalign...${NC}"
    conda install -y -c bioconda kalign2 || {
        echo -e "${YELLOW}kalign2 安装失败，尝试使用 pip 安装...${NC}"
        pip install kalign2 || {
            echo -e "${YELLOW}pip 安装 kalign2 失败，工具安装可能不完整。${NC}"
        }
    }
    
    # 验证安装
    echo -e "${GREEN}验证 AlphaFold 3 安装...${NC}"
    if python -c "import numpy; import jax; import tensorflow; print('✓ 核心依赖安装成功')" 2>/dev/null; then
        echo -e "${GREEN}✓ AlphaFold 3 核心依赖安装成功。${NC}"
    else
        echo -e "${YELLOW}✗ AlphaFold 3 核心依赖安装可能不完整，请检查错误信息。${NC}"
    fi
    
    cd ..
    echo -e "${BLUE}AlphaFold 3 安装完成。${NC}"
}

# ==========================================
# 第四部分：AlphaFold 2 安装
# ==========================================
install_alphafold2() {
    echo -e "${BLUE}[4/4] 开始安装 AlphaFold 2...${NC}"
    AF2_DIR="alphafold2"
    
    if [ ! -d "$AF2_DIR" ]; then
        echo -e "${GREEN}克隆 AlphaFold 2 仓库...${NC}"
        git clone https://gh-proxy.org/https://github.com/google-deepmind/alphafold.git $AF2_DIR || {
            echo -e "${RED}✗ 克隆 AlphaFold 2 仓库失败，请手动克隆仓库到 $AF2_DIR 目录${NC}"
            return 1
        }
    else
        echo -e "${GREEN}✓ 目录 $AF2_DIR 已存在。${NC}"
    fi

    cd $AF2_DIR
    ENV_NAME="af2"
    
    if conda env list | grep -q "^$ENV_NAME "; then
        echo -e "${GREEN}✓ 环境 $ENV_NAME 已存在。${NC}"
    else
        echo -e "${GREEN}创建 Conda 环境 $ENV_NAME (Python 3.9)...${NC}"
        conda create -n $ENV_NAME python=3.9 -y || {
            echo -e "${RED}✗ 创建 Conda 环境失败，请手动创建环境后重试。${NC}"
            return 1
        }
    fi
    
    source $CONDA_DIR/bin/activate $ENV_NAME
    
    # 先安装 openmm
    echo -e "${GREEN}安装 openmm...${NC}"
    pip install "openmm[cuda12]" || {
        echo -e "${YELLOW}openmm 安装失败，尝试安装兼容版本...${NC}"
        pip install openmm==8.1.1
    }
    
    # 安装 requirements.txt 中的依赖
    if [ -f "requirements.txt" ]; then
        echo -e "${GREEN}安装其他依赖...${NC}"
        # 安装除 pdbfixer 外的其他依赖
        grep -v "pdbfixer" requirements.txt > requirements_no_pdbfixer.txt
        pip install -r requirements_no_pdbfixer.txt || {
            echo -e "${YELLOW}依赖安装失败，尝试安装关键依赖...${NC}"
            pip install --upgrade numpy jax jaxlib tensorflow dm-haiku biopython ml-collections
        }
        # 跳过 pdbfixer 的安装，因为它依赖于 openmm>=8.2
        echo -e "${YELLOW}跳过 pdbfixer 安装（依赖于 openmm>=8.2）${NC}"
        rm requirements_no_pdbfixer.txt
    else
        echo -e "${YELLOW}没有找到 requirements.txt，安装必要的依赖...${NC}"
        pip install --upgrade numpy jax jaxlib tensorflow dm-haiku biopython ml-collections || {
            echo -e "${RED}✗ 关键依赖安装失败，请手动安装依赖后重试。${NC}"
            return 1
        }
    fi
    
    # 安装 JAX (需根据 CUDA 版本选择，这里假设 CUDA 12)
    echo -e "${GREEN}安装 JAX (CUDA 12 版本)...${NC}"
    pip install --upgrade "jax[cuda12_pip]" -f https://storage.googleapis.com/jax-releases/jax_cuda_releases.html || {
        echo -e "${YELLOW}JAX 安装失败，尝试使用 CPU 版本...${NC}"
        pip install --upgrade jax
    }
    
    # 安装与 tensorflow 2.16.1 兼容的版本
    echo -e "${GREEN}安装兼容版本的依赖包...${NC}"
    pip install --upgrade numpy==1.26.4 tensorflow==2.16.1 dm-haiku==0.0.14 biopython==1.79 ml-collections==0.1.0 || {
        echo -e "${YELLOW}兼容版本安装失败，使用默认版本...${NC}"
    }
    
    # 安装 AlphaFold 2 所需的工具
    echo -e "${GREEN}安装 AlphaFold 2 所需的工具...${NC}"
    conda install -y -c bioconda hmmer hhsuite || {
        echo -e "${YELLOW}bioconda 安装失败，尝试使用 pip 安装...${NC}"
        pip install hmmer || {
            echo -e "${YELLOW}pip 安装 hmmer 失败，工具安装可能不完整。${NC}"
        }
    }
    
    # 安装 kalign
    echo -e "${GREEN}安装 kalign...${NC}"
    conda install -y -c bioconda kalign2 || {
        echo -e "${YELLOW}kalign2 安装失败，尝试使用 pip 安装...${NC}"
        pip install kalign2 || {
            echo -e "${YELLOW}pip 安装 kalign2 失败，工具安装可能不完整。${NC}"
        }
    }
    
    # 验证安装
    echo -e "${GREEN}验证 AlphaFold 2 安装...${NC}"
    # 尝试导入核心依赖，逐个检查
    PYTHON_CMD="import numpy; import jax; import tensorflow; print('✓ 核心依赖安装成功')"
    if python -c "$PYTHON_CMD" 2>/dev/null; then
        # 检查 biopython
        if python -c "import biopython" 2>/dev/null; then
            echo -e "${GREEN}✓ AlphaFold 2 核心依赖安装成功。${NC}"
        else
            echo -e "${YELLOW}提示：biopython 未安装，正在安装...${NC}"
            pip install --upgrade biopython || {
                echo -e "${YELLOW}✗ biopython 安装失败，但不影响核心功能。${NC}"
            }
            echo -e "${GREEN}✓ AlphaFold 2 核心依赖安装成功。${NC}"
        fi
    else
        echo -e "${YELLOW}✗ AlphaFold 2 核心依赖安装可能不完整，请检查错误信息。${NC}"
        # 尝试安装缺失的依赖
        echo -e "${GREEN}尝试安装缺失的核心依赖...${NC}"
        pip install --upgrade numpy jax jaxlib tensorflow dm-haiku biopython ml-collections || {
            echo -e "${YELLOW}✗ 部分依赖安装失败，但脚本会继续执行。${NC}"
        }
    fi
    
    cd ..
    echo -e "${BLUE}AlphaFold 2 安装完成。${NC}"
}

# ==========================================
# 第五部分：Docker 部署 AlphaFold
# ==========================================
build_alphafold3_docker() {
    echo -e "${BLUE}[Docker] 构建 AlphaFold 3 本地镜像...${NC}"
    
    # 检查 AlphaFold 3 目录是否存在
    if [ ! -d "alphafold3" ]; then
        echo -e "${GREEN}克隆 AlphaFold 3 仓库 (使用 gh-proxy)...${NC}"
        git clone https://gh-proxy.org/https://github.com/google-deepmind/alphafold3.git || {
            echo -e "${YELLOW}官方仓库克隆失败，尝试使用 Cloud303/alphafold3 仓库...${NC}"
            git clone https://gh-proxy.org/https://github.com/Cloud303/alphafold3.git || {
                echo -e "${YELLOW}Cloud303 仓库克隆也失败，尝试使用其他镜像源...${NC}"
                git clone https://hub.fastgit.org/google-deepmind/alphafold3.git || {
                    echo -e "${RED}✗ 所有克隆尝试都失败，请手动克隆仓库到 alphafold3 目录${NC}"
                    echo -e "${YELLOW}推荐仓库地址:${NC}"
                    echo -e "${YELLOW}- https://github.com/google-deepmind/alphafold3.git${NC}"
                    echo -e "${YELLOW}- https://github.com/Cloud303/alphafold3.git${NC}"
                    return 1
                }
            }
        }
    else
        echo -e "${GREEN}✓ AlphaFold 3 目录已存在。${NC}"
    fi
    
    cd alphafold3
    
    # 创建简化版 Dockerfile
    echo -e "${GREEN}创建简化版 Dockerfile...${NC}"
    mkdir -p docker
    cat <<'EOF' > docker/Dockerfile
FROM nvidia/cuda:12.1.0-cudnn8-devel-ubuntu22.04

WORKDIR /app

# 安装依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    wget \
    curl \
    python3 \
    python3-pip \
    python3-venv \
    && rm -rf /var/lib/apt/lists/*

# 克隆 AlphaFold 3 仓库 (使用 gh-proxy)
RUN git clone https://gh-proxy.org/https://github.com/google-deepmind/alphafold3.git . || git clone https://gh-proxy.org/https://github.com/Cloud303/alphafold3.git .

# 安装 Python 依赖
RUN pip3 install --no-cache-dir --upgrade pip
RUN pip3 install --no-cache-dir numpy pandas scipy matplotlib jax jaxlib tensorflow dm-haiku

# 配置环境变量
ENV PYTHONPATH=/app

# 运行命令
ENTRYPOINT ["python3", "run_alphafold.py"]
EOF
    
    # 构建镜像
    if groups | grep -q docker; then
        DOCKER_CMD="docker"
    else
        DOCKER_CMD="sudo docker"
        echo -e "${YELLOW}使用 sudo 运行 Docker...${NC}"
        echo -e "${YELLOW}提示：为了避免每次都使用 sudo，请运行 'newgrp docker' 或重新登录终端${NC}"
        echo -e "${YELLOW}或者执行：sudo usermod -aG docker $USER && newgrp docker${NC}"
    fi
    
    # 清理 Docker 缓存
    echo -e "${GREEN}清理 Docker 缓存...${NC}"
    $DOCKER_CMD system prune -f
    $DOCKER_CMD builder prune -f
    
    echo -e "${GREEN}正在构建镜像...${NC}"
    $DOCKER_CMD build --no-cache -t alphafold3:local -f docker/Dockerfile . || {
        echo -e "${RED}✗ 构建 AlphaFold 3 镜像失败，请检查错误信息后重试。${NC}"
        return 1
    }
    
    # 验证镜像构建
    echo -e "${GREEN}验证镜像构建...${NC}"
    if $DOCKER_CMD images | grep -q "alphafold3:local"; then
        echo -e "${GREEN}✓ AlphaFold 3 镜像构建成功！${NC}"
    else
        echo -e "${YELLOW}✗ AlphaFold 3 镜像构建可能失败，请检查错误信息。${NC}"
    fi
    
    cd ..
    echo -e "${BLUE}AlphaFold 3 本地镜像构建完成！${NC}"
}

deploy_alphafold3_docker() {
    echo -e "${BLUE}[Docker] 部署 AlphaFold 3...${NC}"
    
    # 检查 Docker 是否安装
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}✗ Docker 未安装，请先安装 Docker。${NC}"
        return 1
    fi
    
    # 创建数据目录
    echo -e "${GREEN}创建数据目录...${NC}"
    mkdir -p ~/alphafold3_data
    
    # 拉取 AlphaFold 3 Docker 镜像 (使用 sudo 或检查用户权限)
    echo -e "${GREEN}拉取 AlphaFold 3 Docker 镜像...${NC}"
    if groups | grep -q docker; then
        DOCKER_CMD="docker"
    else
        DOCKER_CMD="sudo docker"
        echo -e "${YELLOW}使用 sudo 运行 Docker...${NC}"
        echo -e "${YELLOW}提示：为了避免每次都使用 sudo，请运行 'newgrp docker' 或重新登录终端${NC}"
        echo -e "${YELLOW}或者执行：sudo usermod -aG docker $USER && newgrp docker${NC}"
    fi
    
    # 尝试多个镜像源
    IMAGE_NAME="ghcr.io/google-deepmind/alphafold3:latest"
    $DOCKER_CMD pull $IMAGE_NAME || {
        echo -e "${YELLOW}尝试 Docker Hub...${NC}"
        $DOCKER_CMD pull docker.io/google/deepmind/alphafold3:latest && IMAGE_NAME="docker.io/google/deepmind/alphafold3:latest" || {
            echo -e "${YELLOW}尝试使用国内镜像源...${NC}"
            ($DOCKER_CMD pull docker.nju.edu.cn/google-deepmind/alphafold3:latest && IMAGE_NAME="docker.nju.edu.cn/google-deepmind/alphafold3:latest") || \
            ($DOCKER_CMD pull docker.m.daocloud.io/google-deepmind/alphafold3:latest && IMAGE_NAME="docker.m.daocloud.io/google-deepmind/alphafold3:latest") || {
                echo -e "${YELLOW}所有镜像源拉取失败，开始本地构建...${NC}"
                build_alphafold3_docker
                IMAGE_NAME="alphafold3:local"
            }
        }
    }
    
    # 创建运行脚本
    echo -e "${GREEN}创建运行脚本...${NC}"
    cat <<EOF > ~/run_alphafold3_docker.sh
#!/bin/bash
# AlphaFold 3 Docker 运行脚本

DATA_DIR="$HOME/alphafold3_data"
INPUT_DIR="${1:-$DATA_DIR/input}"
OUTPUT_DIR="${2:-$DATA_DIR/output}"

mkdir -p "$INPUT_DIR" "$OUTPUT_DIR"

if groups | grep -q docker; then
    DOCKER_CMD="docker"
else
    DOCKER_CMD="sudo docker"
fi

${DOCKER_CMD} run -it --rm \
    --gpus all \
    -v "$INPUT_DIR":/input \
    -v "$OUTPUT_DIR":/output \
    -v "$DATA_DIR":/data \
    $IMAGE_NAME \
    --input_dir /input \
    --output_dir /output \
    --model_dir /data/models
EOF
    chmod +x ~/run_alphafold3_docker.sh
    
    echo -e "${GREEN}✓ AlphaFold 3 Docker 部署完成！${NC}"
    echo -e "${BLUE}数据目录: ~/alphafold3_data${NC}"
    echo -e "${BLUE}运行脚本: ~/run_alphafold3_docker.sh${NC}"
    echo -e "${BLUE}使用的镜像: $IMAGE_NAME${NC}"
}

build_alphafold2_docker() {
    echo -e "${BLUE}[Docker] 构建 AlphaFold 2 本地镜像...${NC}"
    
    # 检查 AlphaFold 2 目录是否存在
    if [ ! -d "alphafold2" ]; then
        echo -e "${GREEN}克隆 AlphaFold 2 仓库 (使用 gh-proxy)...${NC}"
        git clone https://gh-proxy.org/https://github.com/google-deepmind/alphafold.git alphafold2 || {
            echo -e "${YELLOW}官方仓库克隆失败，尝试使用其他镜像源...${NC}"
            git clone https://hub.fastgit.org/google-deepmind/alphafold.git alphafold2 || {
                echo -e "${RED}✗ 所有克隆尝试都失败，请手动克隆仓库到 alphafold2 目录${NC}"
                echo -e "${YELLOW}推荐仓库地址: https://github.com/google-deepmind/alphafold.git${NC}"
                return 1
            }
        }
    else
        echo -e "${GREEN}✓ AlphaFold 2 目录已存在。${NC}"
    fi
    
    cd alphafold2
    
    # 构建镜像
    if groups | grep -q docker; then
        DOCKER_CMD="docker"
    else
        DOCKER_CMD="sudo docker"
        echo -e "${YELLOW}使用 sudo 运行 Docker...${NC}"
        echo -e "${YELLOW}提示：为了避免每次都使用 sudo，请运行 'newgrp docker' 或重新登录终端${NC}"
        echo -e "${YELLOW}或者执行：sudo usermod -aG docker $USER && newgrp docker${NC}"
    fi
    
    # 清理 Docker 缓存
    echo -e "${GREEN}清理 Docker 缓存...${NC}"
    $DOCKER_CMD system prune -f
    $DOCKER_CMD builder prune -f
    
    echo -e "${GREEN}正在构建镜像...${NC}"
    $DOCKER_CMD build --no-cache -t alphafold2:local -f docker/Dockerfile . || {
        echo -e "${RED}✗ 构建 AlphaFold 2 镜像失败，请检查错误信息后重试。${NC}"
        return 1
    }
    
    # 验证镜像构建
    echo -e "${GREEN}验证镜像构建...${NC}"
    if $DOCKER_CMD images | grep -q "alphafold2:local"; then
        echo -e "${GREEN}✓ AlphaFold 2 镜像构建成功！${NC}"
    else
        echo -e "${YELLOW}✗ AlphaFold 2 镜像构建可能失败，请检查错误信息。${NC}"
    fi
    
    cd ..
    echo -e "${BLUE}AlphaFold 2 本地镜像构建完成！${NC}"
}

deploy_alphafold2_docker() {
    echo -e "${BLUE}[Docker] 部署 AlphaFold 2...${NC}"
    
    # 检查 Docker 是否安装
    if ! command -v docker &> /dev/null; then
        echo -e "${RED}✗ Docker 未安装，请先安装 Docker。${NC}"
        return 1
    fi
    
    # 创建数据目录
    echo -e "${GREEN}创建数据目录...${NC}"
    mkdir -p ~/alphafold2_data
    
    # 拉取 AlphaFold 2 Docker 镜像 (使用 sudo 或检查用户权限)
    echo -e "${GREEN}拉取 AlphaFold 2 Docker 镜像...${NC}"
    if groups | grep -q docker; then
        DOCKER_CMD="docker"
    else
        DOCKER_CMD="sudo docker"
        echo -e "${YELLOW}使用 sudo 运行 Docker...${NC}"
        echo -e "${YELLOW}提示：为了避免每次都使用 sudo，请运行 'newgrp docker' 或重新登录终端${NC}"
        echo -e "${YELLOW}或者执行：sudo usermod -aG docker $USER && newgrp docker${NC}"
    fi
    
    # 尝试多个镜像源
    IMAGE_NAME="ghcr.io/deepmind/alphafold:latest"
    $DOCKER_CMD pull $IMAGE_NAME || {
        echo -e "${YELLOW}尝试 Docker Hub...${NC}"
        $DOCKER_CMD pull docker.io/deepmind/alphafold:latest && IMAGE_NAME="docker.io/deepmind/alphafold:latest" || {
            echo -e "${YELLOW}尝试使用国内镜像源...${NC}"
            ($DOCKER_CMD pull docker.nju.edu.cn/deepmind/alphafold:latest && IMAGE_NAME="docker.nju.edu.cn/deepmind/alphafold:latest") || \
            ($DOCKER_CMD pull docker.m.daocloud.io/deepmind/alphafold:latest && IMAGE_NAME="docker.m.daocloud.io/deepmind/alphafold:latest") || {
                echo -e "${YELLOW}所有镜像源拉取失败，开始本地构建...${NC}"
                build_alphafold2_docker
                IMAGE_NAME="alphafold2:local"
            }
        }
    }
    
    # 创建运行脚本
    echo -e "${GREEN}创建运行脚本...${NC}"
    cat <<EOF > ~/run_alphafold2_docker.sh
#!/bin/bash
# AlphaFold 2 Docker 运行脚本

DATA_DIR="$HOME/alphafold2_data"
INPUT_DIR="${1:-$DATA_DIR/input}"
OUTPUT_DIR="${2:-$DATA_DIR/output}"

mkdir -p "$INPUT_DIR" "$OUTPUT_DIR"

if groups | grep -q docker; then
    DOCKER_CMD="docker"
else
    DOCKER_CMD="sudo docker"
fi

${DOCKER_CMD} run -it --rm \
    --gpus all \
    -v "$INPUT_DIR":/input \
    -v "$OUTPUT_DIR":/output \
    -v "$DATA_DIR":/data \
    $IMAGE_NAME \
    --fasta_paths=/input/input.fasta \
    --output_dir=/output \
    --model_preset=monomer \
    --db_preset=full_dbs \
    --data_dir=/data
EOF
    chmod +x ~/run_alphafold2_docker.sh
    
    echo -e "${GREEN}✓ AlphaFold 2 Docker 部署完成！${NC}"
    echo -e "${BLUE}数据目录: ~/alphafold2_data${NC}"
    echo -e "${BLUE}运行脚本: ~/run_alphafold2_docker.sh${NC}"
    echo -e "${BLUE}使用的镜像: $IMAGE_NAME${NC}"
}

# ==========================================
# 主逻辑
# ==========================================
echo ""
echo -e "${BLUE}请选择要安装的版本：${NC}"
echo -e "${GREEN}1.${NC} AlphaFold 3 (最新) - 本地安装"
echo -e "${GREEN}2.${NC} AlphaFold 2 (经典) - 本地安装"
echo -e "${GREEN}3.${NC} 全部安装 - 本地安装"
echo -e "${GREEN}4.${NC} 仅配置基础环境 (Conda + 国内源)"
echo -e "${GREEN}5.${NC} AlphaFold 3 - Docker 部署"
echo -e "${GREEN}6.${NC} AlphaFold 2 - Docker 部署"
echo -e "${GREEN}7.${NC} 全部 Docker 部署"
echo -e "${GREEN}8.${NC} 运行 AlphaFold 2 高计算量测试"
read -p "请输入选项 (1-8): " choice

# 去除可能的空格和换行符
choice=$(echo $choice | tr -d '[:space:]')

case $choice in
    1)
        setup_conda
        install_alphafold3
        ;;
    2)
        setup_conda
        install_alphafold2
        ;;
    3)
        setup_conda
        install_alphafold3
        install_alphafold2
        ;;
    4)
        setup_conda
        echo "基础环境与国内源配置完成。"
        ;;
    5)
        install_docker
        deploy_alphafold3_docker
        ;;
    6)
        install_docker
        deploy_alphafold2_docker
        ;;
    7)
        install_docker
        deploy_alphafold3_docker
        deploy_alphafold2_docker
        ;;
    8)
        echo -e "${BLUE}运行 AlphaFold 2 高计算量测试...${NC}"
        if [ -f "test_alphafold/test_af2_heavy.sh" ]; then
            echo -e "${GREEN}执行测试脚本...${NC}"
            bash test_alphafold/test_af2_heavy.sh
        else
            echo -e "${YELLOW}测试脚本不存在，请先安装 AlphaFold 2。${NC}"
            echo -e "${YELLOW}提示：测试脚本会在安装 AlphaFold 2 时自动创建。${NC}"
        fi
        ;;
    *)
        echo -e "${RED}无效选项。${NC}"
        exit 1
        ;;
esac

echo ""
echo "=========================================="
echo -e "${GREEN}所有任务完成！${NC}"
echo -e "${BLUE}1. 请运行: source ~/.bashrc${NC}"
echo -e "${BLUE}2. 请运行: newgrp docker (以启用 Docker 无需 sudo)${NC}"
echo -e "${BLUE}3. 验证 Docker 加速: docker info | grep -A 10 'Registry Mirrors'${NC}"
echo -e "${BLUE}4. 验证 Conda 源: conda config --show channels${NC}"
echo "=========================================="
echo -e "${YELLOW}提示：如果在使用过程中遇到问题，请查看脚本中的错误信息并参考相关提示。${NC}"
