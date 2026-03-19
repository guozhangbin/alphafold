#!/bin/bash

# AlphaFold GitHub 上传脚本
# 功能：自动将本地修改上传到 GitHub 仓库

set -e

# 配置变量
REPO_URL=""
BRANCH="main"
COMMIT_MESSAGE=""

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 打印帮助信息
print_help() {
    echo "用法: $0 [选项]"
    echo ""
    echo "选项:"
    echo "  -r, --repo <仓库URL>     设置 GitHub 仓库 URL"
    echo "  -b, --branch <分支名>    设置分支名 (默认: main)"
    echo "  -m, --message <提交信息> 设置提交信息"
    echo "  -h, --help              显示帮助信息"
    echo ""
    echo "示例:"
    echo "  $0 -r https://github.com/username/alphafold.git -m '更新安装脚本'"
    echo "  $0 --repo https://github.com/username/alphafold.git --branch master --message '更新文档'"
}

# 检查 git 是否安装
check_git() {
    if ! command -v git &> /dev/null; then
        echo -e "${RED}错误: git 未安装，请先安装 git${NC}"
        exit 1
    fi
}

# 检查是否为 git 仓库
check_repo() {
    if [ ! -d ".git" ]; then
        echo -e "${YELLOW}当前目录不是 git 仓库，正在初始化...${NC}"
        git init
        echo -e "${GREEN}git 仓库初始化完成${NC}"
    fi
}

# 配置用户信息
config_git() {
    if [ -z "$(git config user.email)" ]; then
        echo -e "${YELLOW}请配置 git 用户邮箱:${NC}"
        read -p "邮箱: " email
        git config user.email "$email"
    fi

    if [ -z "$(git config user.name)" ]; then
        echo -e "${YELLOW}请配置 git 用户名:${NC}"
        read -p "用户名: " username
        git config user.name "$username"
    fi
}

# 添加远程仓库
add_remote() {
    if [ -n "$REPO_URL" ]; then
        # 检查远程仓库是否已存在
        if git remote | grep -q origin; then
            echo -e "${YELLOW}远程仓库 origin 已存在，更新为新地址...${NC}"
            git remote set-url origin "$REPO_URL"
        else
            echo -e "${YELLOW}添加远程仓库 origin...${NC}"
            git remote add origin "$REPO_URL"
        fi
        echo -e "${GREEN}远程仓库配置完成: $REPO_URL${NC}"
    fi
}

# 查看修改状态
show_status() {
    echo -e "${YELLOW}当前修改状态:${NC}"
    git status
}

# 添加文件到暂存区
add_files() {
    echo -e "${YELLOW}添加文件到暂存区...${NC}"
    git add -A
    echo -e "${GREEN}文件添加完成${NC}"
}

# 提交修改
commit_changes() {
    if [ -z "$COMMIT_MESSAGE" ]; then
        echo -e "${YELLOW}请输入提交信息:${NC}"
        read -p "提交信息: " COMMIT_MESSAGE
    fi

    if [ -z "$COMMIT_MESSAGE" ]; then
        COMMIT_MESSAGE="更新于 $(date '+%Y-%m-%d %H:%M:%S')"
    fi

    echo -e "${YELLOW}提交修改: $COMMIT_MESSAGE${NC}"
    git commit -m "$COMMIT_MESSAGE"
    echo -e "${GREEN}提交完成${NC}"
}

# 推送到远程仓库
push_to_remote() {
    echo -e "${YELLOW}推送 到远程仓库...${NC}"

    # 检查分支是否存在
    if ! git rev-parse --verify "$BRANCH" &> /dev/null; then
        echo -e "${YELLOW}分支 $BRANCH 不存在，创建并推送...${NC}"
        git push -u origin "$BRANCH"
    else
        git push origin "$BRANCH"
    fi

    echo -e "${GREEN}推送完成!${NC}"
}

# 配置 GitHub 代理
config_proxy() {
    # 配置 git 代理
    echo -e "${YELLOW}是否需要配置 git 代理? (y/n)${NC}"
    read -r need_proxy

    if [ "$need_proxy" = "y" ] || [ "$need_proxy" = "Y" ]; then
        echo -e "${YELLOW}请输入代理地址 (例如: https://gh-proxy.com/):${NC}"
        read -r proxy_url

        if [ -n "$proxy_url" ]; then
            git config --global url."$proxy_url".insteadOf "https://github.com/"
            git config --global url."$proxy_url".insteadOf "git@github.com:"
            echo -e "${GREEN}代理配置完成: $proxy_url${NC}"
        fi
    fi
}

# 主函数
main() {
    echo "=========================================="
    echo "AlphaFold GitHub 上传脚本"
    echo "=========================================="
    echo ""

    # 解析命令行参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -r|--repo)
                REPO_URL="$2"
                shift 2
                ;;
            -b|--branch)
                BRANCH="$2"
                shift 2
                ;;
            -m|--message)
                COMMIT_MESSAGE="$2"
                shift 2
                ;;
            -h|--help)
                print_help
                exit 0
                ;;
            *)
                echo -e "${RED}未知选项: $1${NC}"
                print_help
                exit 1
                ;;
        esac
    done

    # 检查 git
    check_git

    # 检查仓库
    check_repo

    # 配置 git
    config_git

    # 配置代理
    config_proxy

    # 添加远程仓库
    add_remote

    # 显示状态
    show_status

    # 询问是否继续
    echo -e "${YELLOW}是否继续上传? (y/n)${NC}"
    read -r continue_upload

    if [ "$continue_upload" != "y" ] && [ "$continue_upload" != "Y" ]; then
        echo "已取消上传"
        exit 0
    fi

    # 添加文件
    add_files

    # 提交修改
    commit_changes

    # 推送到远程仓库
    push_to_remote

    echo ""
    echo "=========================================="
    echo -e "${GREEN}上传成功!${NC}"
    echo "=========================================="
}

# 运行主函数
main "$@"
