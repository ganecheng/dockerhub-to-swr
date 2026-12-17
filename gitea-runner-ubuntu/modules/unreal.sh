#!/usr/bin/env bash
# Unreal Engine 5.9 构建环境（系统依赖 + 非 root 用户）+ Blender 资产制作工具 + 免费中文字体 + Emscripten SDK 安装模块
set -exuo pipefail
source "$(dirname "$0")/common.sh"

install_unreal_system_deps
install_unreal_chinese_fonts \
  "${NOTO_CJK_VERSION:?NOTO_CJK_VERSION is required}" \
  "${NOTO_SERIF_CJK_VERSION:?NOTO_SERIF_CJK_VERSION is required}"
install_unreal_user "${UE_USER:?UE_USER is required}"
install_blender "${BLENDER_VERSION:?BLENDER_VERSION is required}"
install_emsdk "${EMSCRIPTEN_VERSION:?EMSCRIPTEN_VERSION is required}" "${UE_USER:?UE_USER is required}"
