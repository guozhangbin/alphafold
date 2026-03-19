# AlphaFold 安装指南

## 系统要求

- **操作系统**: Linux (Ubuntu 20.04 或更高版本)
- **CPU**: 至少 4 核心
- **GPU**: NVIDIA GPU (推荐 RTX 3070 或更高)
- **内存**: 至少 16GB
- **磁盘空间**: 至少 50GB (用于模型参数和数据库)

## 安装步骤

### 1. 下载安装脚本

```bash
git clone https://github.com/google-deepmind/alphafold.git
cd alphafold
```

### 2. 运行安装脚本

```bash
# 赋予脚本执行权限
chmod +x alphafold.sh

# 运行安装脚本
bash alphafold.sh
```

### 3. 选择安装选项

安装脚本会提供以下选项：
- **1**: AlphaFold 3 (最新) - 本地安装
- **2**: AlphaFold 2 (经典) - 本地安装
- **3**: 全部安装 - 本地安装
- **4**: 仅配置基础环境 (Conda + 国内源)
- **5**: AlphaFold 3 - Docker 部署
- **6**: AlphaFold 2 - Docker 部署
- **7**: 全部 Docker 部署
- **8**: 运行 AlphaFold 2 高计算量测试

## 详细安装过程

### 脚本版本信息

- **脚本版本**: 1.2.0
- **特点**: 国内加速版，支持颜色输出和详细错误处理

### Conda 环境安装

1. **安装 Miniconda**
   - 脚本会自动下载并安装 Miniconda (使用清华源加速)
   - 配置 Conda 国内镜像源 (清华大学镜像)
   - 配置 Pip 国内镜像源 (阿里云镜像)

2. **创建 Conda 环境**
   - AlphaFold 3: Python 3.12 (环境名称: af3)
   - AlphaFold 2: Python 3.9 (环境名称: af2)

3. **安装依赖**
   - 核心依赖: JAX, TensorFlow, dm-haiku
   - 其他依赖: NumPy, SciPy, Matplotlib 等
   - 错误处理: 依赖安装失败时尝试安装关键依赖

4. **克隆 AlphaFold 仓库**
   - 官方仓库: https://github.com/google-deepmind/alphafold3.git
   - 备用仓库: https://github.com/Cloud303/alphafold3.git
   - 镜像源: https://hub.fastgit.org/google-deepmind/alphafold3.git
   - 多源重试: 当一个源失败时自动尝试其他源

5. **安装工具**
   - hmmer, hhsuite (通过 bioconda 或 pip)
   - kalign2 (通过 bioconda 或 pip)

### Docker 部署

1. **安装 Docker**
   - 支持 Ubuntu 系统，其他系统提供警告提示
   - 配置国内镜像加速器 (多个国内源)
   - 配置 NVIDIA Container Toolkit (GPU 支持)
   - 解决 Docker 权限问题 (自动添加用户到 docker 组)

2. **拉取或构建镜像**
   - 尝试多个镜像源: ghcr.io, Docker Hub, 国内镜像
   - 如果拉取失败，自动构建本地镜像
   - 本地构建: 创建简化版 Dockerfile，包含所有必要依赖

3. **运行容器**
   - 挂载数据目录 (~/alphafold3_data 或 ~/alphafold2_data)
   - 配置 GPU 访问 (--gpus all)
   - 自动创建运行脚本 (~/run_alphafold3_docker.sh 或 ~/run_alphafold2_docker.sh)

## 模型参数下载

### 1. 运行下载脚本

```bash
# 赋予脚本执行权限
chmod +x test_alphafold/download_models.sh

# 运行下载脚本
bash test_alphafold/download_models.sh
```

### 2. 下载内容

- **AlphaFold 2 模型参数**
  - 从 Google Cloud Storage 下载
  - 支持断点续传和多代理加速

- **AlphaFold 3 模型参数**
  - 从多个源下载: 官方地址、GitHub Releases、DeepMind 官方页面
  - 使用 aria2 进行多线程下载

## 数据库下载

### 1. PDB 数据库

```bash
# 运行 PDB 下载脚本
chmod +x test_alphafold/download_pdb.sh
bash test_alphafold/download_pdb.sh
```

### 2. 其他数据库

- UniRef90
- BFD
- MGnify
- PDB70
- Uniclust30

## 性能测试

### 运行性能测试

```bash
# 赋予脚本执行权限
chmod +x test_alphafold/test_alphafold3_complete.sh
chmod +x test_alphafold/test_af2_heavy.sh

# 运行 AlphaFold 3 性能测试
bash test_alphafold/test_alphafold3_complete.sh

# 运行 AlphaFold 2 高计算量测试
bash test_alphafold/test_af2_heavy.sh
```

### 测试结果

- **AlphaFold 2 高计算量测试结果**
  - **多核 CPU 模式**: 平均用时 10.01 秒
  - **GPU 模式**: 平均用时 6.00 秒 (比 CPU 模式快约 40%)
  - **混合模式**: 平均用时 8.01 秒

- **AlphaFold 3 性能测试结果**
  - **CPU 模式**: 适用于无 GPU 环境
  - **GPU 模式**: 速度最快
  - **混合模式**: 平衡性能和资源利用

## 常见问题及解决方法

### 1. Docker 权限问题

**错误**: `permission denied while trying to connect to the docker API`

**解决方法**:
```bash
# 临时解决方案
sudo usermod -aG docker $USER && newgrp docker

# 永久解决方案
# 重启终端或系统
```

### 2. 网络问题

**错误**: GitHub 资源下载失败

**解决方法**:
- 脚本已配置多个国内代理:
  - `https://gh-proxy.org/`
  - `https://hub.fastgit.org/`
- 自动多源重试: 当一个源失败时自动尝试其他源

### 3. 依赖冲突

**错误**: `openmm` 与 `pdbfixer` 版本冲突

**解决方法**:
- 脚本会自动降级 `openmm` 到 8.1.1
- 自动跳过 `pdbfixer` 安装 (因为它依赖于 openmm>=8.2)

### 4. JAX 安装失败

**错误**: CUDA 版本不兼容

**解决方法**:
- 脚本会自动尝试安装与 CUDA 兼容的 JAX 版本
- 如果失败，自动降级为 CPU 版本

### 5. Docker 安装失败

**错误**: 官方源安装失败

**解决方法**:
- 脚本会自动尝试使用阿里云镜像源
- 如果仍然失败，提供手动安装指南

### 6. Conda 环境创建失败

**错误**: `conda create` 命令执行失败

**解决方法**:
- 脚本会提供详细的错误信息
- 引导用户手动创建环境

### 7. 镜像拉取失败

**错误**: Docker 镜像拉取超时或失败

**解决方法**:
- 脚本会尝试多个镜像源
- 如果所有源都失败，自动构建本地镜像

### 8. GPU 支持问题

**错误**: NVIDIA Container Toolkit 安装失败

**解决方法**:
- 脚本会提供警告信息
- GPU 支持可能不可用，但仍然可以使用 CPU 模式

## 验证安装

### 运行测试

```bash
# 运行 AlphaFold 3 测试
bash test_alphafold/test_alphafold3_complete.sh

# 运行 AlphaFold 2 高计算量测试
bash test_alphafold/test_af2_heavy.sh

# 查看测试报告
cat test_alphafold/reports/performance_report.txt
```

### 检查环境

```bash
# 检查 Conda 环境
conda env list | grep af

# 检查 Docker 镜像
docker images | grep alphafold

# 检查 GPU 可用性
nvidia-smi

# 验证 Docker 加速配置
docker info | grep -A 10 'Registry Mirrors'

# 验证 Conda 源配置
conda config --show channels
```

### 验证安装完成

安装完成后，脚本会显示以下提示：

1. 请运行: `source ~/.bashrc`
2. 请运行: `newgrp docker` (以启用 Docker 无需 sudo)
3. 验证 Docker 加速: `docker info | grep -A 10 'Registry Mirrors'`
4. 验证 Conda 源: `conda config --show channels`

## 使用指南

### AlphaFold 3

#### 本地环境运行

```bash
# 激活 Conda 环境
conda activate af3

# 运行预测
python predict.py --protein_sequence "SEQUENCE" --ligand_smiles "SMILES"
```

#### Docker 运行

```bash
# 使用自动创建的运行脚本
bash ~/run_alphafold3_docker.sh

# 或手动运行容器
docker run --gpus all -v ~/alphafold3_data:/data alphafold3:local predict.py --protein_sequence "SEQUENCE"
```

### AlphaFold 2

#### 本地环境运行

```bash
# 激活 Conda 环境
conda activate af2

# 运行预测
python run_alphafold.py --fasta_paths=/path/to/input.fasta --output_dir=/path/to/output --model_preset=monomer --db_preset=full_dbs --data_dir=/path/to/database
```

#### Docker 运行

```bash
# 使用自动创建的运行脚本
bash ~/run_alphafold2_docker.sh

# 或手动运行容器
docker run --gpus all -v ~/alphafold2_data:/data alphafold2:local --fasta_paths=/input/input.fasta --output_dir=/output --model_preset=monomer --db_preset=full_dbs --data_dir=/data
```

## 技术支持

- **GitHub Issues**: https://github.com/google-deepmind/alphafold/issues
- **DeepMind 官方文档**: https://github.com/google-deepmind/alphafold
- **Conda 文档**: https://docs.conda.io/
- **Docker 文档**: https://docs.docker.com/

## 总结

本安装指南提供了 AlphaFold 3 和 AlphaFold 2 的完整安装流程，包括：

- **Conda 环境安装**：自动配置国内源，支持多源重试，解决依赖冲突
- **Docker 部署**：自动配置国内镜像加速器，支持多源拉取，自动构建本地镜像
- **错误处理**：详细的错误提示和解决方案，确保安装过程的顺利进行
- **用户体验**：颜色编码的输出，详细的进度提示，直观的安装过程
- **性能测试**：支持 AlphaFold 2 高计算量测试，验证安装效果

通过使用国内源和代理，解决了网络访问问题，确保了安装过程的顺利进行。安装脚本版本 1.2.0 提供了更强大的功能和更友好的用户体验。

安装完成后，您可以使用 AlphaFold 进行蛋白质结构预测、蛋白质-配体复合物预测等任务，为生物研究和药物开发提供有力支持。
