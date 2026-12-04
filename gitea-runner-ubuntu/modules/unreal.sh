#!/usr/bin/env bash
# Unreal Engine Linux 工具链安装模块
set -exuo pipefail
source "$(dirname "$0")/common.sh"

install_unreal_runtime_deps
install_dotnet_sdk "${DOTNET_VERSION:?DOTNET_VERSION is required}"
