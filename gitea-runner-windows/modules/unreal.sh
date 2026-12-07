#!/usr/bin/env bash
# 7-Zip + Blender + Unreal Engine 5.8 工具链校验 安装模块 (Git Bash 版)
set -exuo pipefail
source "$(dirname "$0")/common.sh"

install_7zip
verify_unreal_toolchain
install_blender "${BLENDER_VERSION:?BLENDER_VERSION is required}"
