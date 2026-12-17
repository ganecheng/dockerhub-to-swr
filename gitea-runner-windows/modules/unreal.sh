#!/usr/bin/env bash
# 7-Zip + .NET Framework 4.8 SDK + Emscripten SDK + 免费中文字体 + Unreal Engine 5.9 工具链校验 安装模块 (Git Bash 版)
set -exuo pipefail
source "$(dirname "$0")/common.sh"

install_7zip
install_dotnet48_sdk
verify_unreal_toolchain
install_unreal_chinese_fonts \
  "${NOTO_CJK_VERSION:?NOTO_CJK_VERSION is required}" \
  "${NOTO_SERIF_CJK_VERSION:?NOTO_SERIF_CJK_VERSION is required}"
install_emsdk "${EMSCRIPTEN_VERSION:?EMSCRIPTEN_VERSION is required}"
