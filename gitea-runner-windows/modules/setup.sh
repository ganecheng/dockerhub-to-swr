#!/usr/bin/env bash
# Node.js + Gitea Runner 安装模块 (Git Bash 版)
# 对应基础镜像 Dockerfile 的安装逻辑
# VS Build Tools、NuGet、Git 已由基础镜像 (windows) 提供

set -exuo pipefail

# 加载共享函数库（与脚本同目录）
# shellcheck source=common.sh
source "$(dirname "$0")/common.sh"

install_node "${NODE_VERSION:?NODE_VERSION is required}"
install_qwen_code "${QWEN_CODE_VERSION:?QWEN_CODE_VERSION is required}"
install_sculta "${SCULTA_VERSION:?SCULTA_VERSION is required}"
install_fonttools "${FONTTOOLS_VERSION:?FONTTOOLS_VERSION is required}"
install_noto_sans_sc_font "${NOTO_CJK_VERSION:?NOTO_CJK_VERSION is required}"
install_gitea_runner "${GITEA_RUNNER_VERSION:?GITEA_RUNNER_VERSION is required}"
install_github_cli "${GH_VERSION:?GH_VERSION is required}"
install_gitea_cli "${TEA_VERSION:?TEA_VERSION is required}"
