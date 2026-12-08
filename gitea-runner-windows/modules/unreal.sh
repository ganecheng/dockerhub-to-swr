#!/usr/bin/env bash
# 7-Zip + Unreal Engine 5.8 工具链校验 安装模块 (Git Bash 版)
# 不安装 Blender：Windows 容器内没有桌面/GPU 环境，Blender 无法以 -b 后台模式运行
set -exuo pipefail
source "$(dirname "$0")/common.sh"

install_7zip
verify_unreal_toolchain
