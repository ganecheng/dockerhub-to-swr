#!/usr/bin/env bash
# Unreal Engine 构建工具链安装模块 (Git Bash 版)
# 参考 adamrehn/ue4-docker 的 ue4-build-prerequisites (Windows)
set -exuo pipefail
source "$(dirname "$0")/common.sh"

install_unreal_system_dlls
install_unreal_directx_runtime
install_unreal_dxc
install_unreal_vulkan_runtime
install_dotnet_sdk "${DOTNET_VERSION:?DOTNET_VERSION is required}"
