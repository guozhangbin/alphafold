#!/bin/bash

# 设置错误处理
set -e

echo "=========================================="
echo "AlphaFold 模型参数下载脚本 - 国内加速版"
echo "当前时间: $(date)"
echo "=========================================="

# 配置下载目录
MODEL_DIR="$HOME/alphafold_models"
AF2_MODEL_DIR="$MODEL_DIR/af2"
AF3_MODEL_DIR="$MODEL_DIR/af3"

# 创建目录
mkdir -p "$AF2_MODEL_DIR" "$AF3_MODEL_DIR"

# 检查是否安装了 aria2
if ! command -v aria2c &> /dev/null; then
    echo "检测到未安装 aria2，正在安装..."
    sudo apt-get update
    sudo apt-get install -y aria2
    echo "aria2 安装完成！"
fi

# 配置国内加速代理
PROXY="https://gh-proxy.com/"

# 下载 AlphaFold 2 模型参数
download_af2_models() {
    echo "[1/2] 开始下载 AlphaFold 2 模型参数..."
    cd "$AF2_MODEL_DIR"
    
    # 检查是否已经下载完成
    if [ -f "params_1.npz" ] || [ -f "model_1.npz" ]; then
        echo "AlphaFold 2 模型参数已经存在，跳过下载..."
        download_success=true
        cd - > /dev/null
        return 0
    fi
    
    # 模型参数下载链接 (使用国内加速代理)
    AF2_MODELS=(
        "https://storage.googleapis.com/alphafold/alphafold_params_2022-03-02.tar"
        "https://storage.googleapis.com/alphafold/alphafold_params_2022-12-06.tar"
        "https://github.com/google-deepmind/alphafold/releases/download/v2.3.1/alphafold_params_2022-12-06.tar"
    )
    
    # 尝试所有下载链接
    download_success=false
    for model_url in "${AF2_MODELS[@]}"; do
        filename=$(basename "$model_url")
        echo "正在尝试下载 $filename 从 $model_url..."
        
        # 使用 aria2 进行多线程下载，支持断点续传
        aria2c -x 16 -s 16 -k 1M --async-dns=false --continue=true -o "$filename" "$model_url" && {
            # 检查文件大小，确保文件完整
            if [ -f "$filename" ]; then
                file_size=$(stat -c "%s" "$filename")
                if [ "$file_size" -lt 1048576 ]; then  # 小于 1MB 可能是不完整的
                    echo "文件大小异常，可能下载不完整，尝试其他链接..."
                    rm "$filename"
                    continue
                fi
            fi
            
            # 解压模型参数
            echo "正在解压 $filename..."
            if tar -xf "$filename"; then
                rm "$filename"
                download_success=true
                break
            else
                echo "解压失败，文件可能损坏，尝试其他链接..."
                rm "$filename"
                continue
            fi
        }
        
        # 尝试使用代理
        echo "直接下载失败，尝试使用代理..."
        aria2c -x 16 -s 16 -k 1M --async-dns=false -o "$filename" "${PROXY}${model_url}" && {
            # 检查文件大小，确保文件完整
            if [ -f "$filename" ]; then
                file_size=$(stat -c "%s" "$filename")
                if [ "$file_size" -lt 1048576 ]; then  # 小于 1MB 可能是不完整的
                    echo "文件大小异常，可能下载不完整，尝试其他链接..."
                    rm "$filename"
                    continue
                fi
            fi
            
            # 解压模型参数
            echo "正在解压 $filename..."
            if tar -xf "$filename"; then
                rm "$filename"
                download_success=true
                break
            else
                echo "解压失败，文件可能损坏，尝试其他链接..."
                rm "$filename"
                continue
            fi
        }
        
        # 尝试使用其他代理
        echo "代理下载也失败，尝试使用其他代理..."
        alt_proxy="https://hub.fastgit.org/"
        aria2c -x 16 -s 16 -k 1M --async-dns=false -o "$filename" "${alt_proxy}${model_url}" && {
            # 检查文件大小，确保文件完整
            if [ -f "$filename" ]; then
                file_size=$(stat -c "%s" "$filename")
                if [ "$file_size" -lt 1048576 ]; then  # 小于 1MB 可能是不完整的
                    echo "文件大小异常，可能下载不完整，尝试其他链接..."
                    rm "$filename"
                    continue
                fi
            fi
            
            # 解压模型参数
            echo "正在解压 $filename..."
            if tar -xf "$filename"; then
                rm "$filename"
                download_success=true
                break
            else
                echo "解压失败，文件可能损坏，尝试其他链接..."
                rm "$filename"
                continue
            fi
        }
    done
    
    if [ "$download_success" = false ]; then
        echo "所有下载方式都失败，请手动下载模型参数到 $AF2_MODEL_DIR 目录"
        echo "AlphaFold 2 模型参数下载链接:"
        for model_url in "${AF2_MODELS[@]}"; do
            echo "- $model_url"
        done
        echo "下载完成后请解压到当前目录"
        return 1
    fi
    
    echo "AlphaFold 2 模型参数下载完成！"
    cd - > /dev/null
}

# 下载 AlphaFold 3 模型参数
download_af3_models() {
    echo "[2/2] 开始下载 AlphaFold 3 模型参数..."
    cd "$AF3_MODEL_DIR"
    
    # 检查是否已经下载完成
    if [ -f "af3_model_v1.npz" ] || [ -f "model_1.npz" ]; then
        echo "AlphaFold 3 模型参数已经存在，跳过下载..."
        download_success=true
        cd - > /dev/null
        return 0
    fi
    
    # 模型参数下载链接 (使用国内加速代理)
    AF3_MODELS=(
        "https://storage.googleapis.com/alphafold/alphafold3_params_2024-06-07.tar"
        "https://github.com/google-deepmind/alphafold3/releases/download/v1.0.0/alphafold3_params_2024-06-07.tar"
        "https://deepmind.com/datasets/alphafold3-model-params"
    )
    
    # 尝试所有下载链接
    download_success=false
    for model_url in "${AF3_MODELS[@]}"; do
        filename=$(basename "$model_url")
        # 处理特殊情况，确保文件名正确
        if [[ "$filename" == "alphafold3-model-params" ]]; then
            filename="alphafold3_params_2024-06-07.tar"
        fi
        
        echo "正在尝试下载 $filename 从 $model_url..."
        
        # 使用 aria2 进行多线程下载，支持断点续传
        aria2c -x 16 -s 16 -k 1M --async-dns=false --continue=true -o "$filename" "$model_url" && {
            # 检查文件大小，确保文件完整
            if [ -f "$filename" ]; then
                file_size=$(stat -c "%s" "$filename")
                if [ "$file_size" -lt 1048576 ]; then  # 小于 1MB 可能是不完整的
                    echo "文件大小异常，可能下载不完整，尝试其他链接..."
                    rm "$filename"
                    continue
                fi
            fi
            
            # 解压模型参数
            echo "正在解压 $filename..."
            if tar -xf "$filename"; then
                rm "$filename"
                download_success=true
                break
            else
                echo "解压失败，文件可能损坏，尝试其他链接..."
                rm "$filename"
                continue
            fi
        }
        
        # 尝试使用代理
        echo "直接下载失败，尝试使用代理..."
        aria2c -x 16 -s 16 -k 1M --async-dns=false -o "$filename" "${PROXY}${model_url}" && {
            # 检查文件大小，确保文件完整
            if [ -f "$filename" ]; then
                file_size=$(stat -c "%s" "$filename")
                if [ "$file_size" -lt 1048576 ]; then  # 小于 1MB 可能是不完整的
                    echo "文件大小异常，可能下载不完整，尝试其他链接..."
                    rm "$filename"
                    continue
                fi
            fi
            
            # 解压模型参数
            echo "正在解压 $filename..."
            if tar -xf "$filename"; then
                rm "$filename"
                download_success=true
                break
            else
                echo "解压失败，文件可能损坏，尝试其他链接..."
                rm "$filename"
                continue
            fi
        }
    done
    
    if [ "$download_success" = false ]; then
        echo "所有下载方式都失败，请手动下载模型参数到 $AF3_MODEL_DIR 目录"
        echo "AlphaFold 3 模型参数下载指南:"
        echo "1. 访问官方下载页面: https://deepmind.com/datasets/alphafold3-model-params"
        echo "2. 登录 Google 账号并接受使用条款"
        echo "3. 下载模型参数压缩包 (alphafold3_params_2024-06-07.tar)"
        echo "4. 将下载的文件复制到 $AF3_MODEL_DIR 目录"
        echo "5. 解压文件: tar -xf alphafold3_params_2024-06-07.tar"
        echo "6. 删除压缩包: rm alphafold3_params_2024-06-07.tar"
        return 1
    fi
    
    echo "AlphaFold 3 模型参数下载完成！"
    cd - > /dev/null
}

# 主逻辑
echo "请选择要下载的模型版本："
echo "1. AlphaFold 2 模型参数"
echo "2. AlphaFold 3 模型参数"
echo "3. 全部下载"
read -p "请输入选项 (1-3): " choice

case $choice in
    1)
        download_af2_models
        ;;
    2)
        download_af3_models
        ;;
    3)
        download_af2_models
        download_af3_models
        ;;
    *)
        echo "无效选项。"
        exit 1
        ;;
esac

echo ""
echo "=========================================="
echo "模型参数下载完成！"
echo "AlphaFold 2 模型目录: $AF2_MODEL_DIR"
echo "AlphaFold 3 模型目录: $AF3_MODEL_DIR"
echo ""
echo "使用方法:"
echo "1. 运行 AlphaFold 2: 设置 --data_dir 为 $MODEL_DIR"
echo "2. 运行 AlphaFold 3: 设置 --model_dir 为 $AF3_MODEL_DIR"
echo "=========================================="
