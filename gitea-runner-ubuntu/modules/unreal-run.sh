#!/usr/bin/env bash
# 以非 root 用户运行 Unreal Engine 工具（UBT / UAT / 编辑器在 Linux 上拒绝以 root 运行）
# 用法: unreal-run <命令> [参数...]
#   unreal-run "$UE_ROOT/Engine/Build/BatchFiles/RunUAT.sh" BuildCookRun -project=... -noP4 -platform=Win64 ...
# 行为: 把 GITHUB_WORKSPACE（若设置）的属主改为 UE_USER 后，以该用户身份、其 HOME 执行命令，
#       其余环境变量（PATH、UE_ROOT、GITHUB_*）原样保留。引擎目录由 unreal-install 安装时已归属该用户；
#       bind mount 进来的引擎目录需自行保证对该用户可读写
set -euo pipefail

if [[ $# -eq 0 ]]; then
  echo "用法: unreal-run <命令> [参数...]" >&2
  exit 2
fi

ue_user=${UE_USER:-ue4}
if [[ $(id -un) == "${ue_user}" ]]; then
  exec "$@"
fi
if [[ $(id -u) -ne 0 ]]; then
  echo "ERROR: 当前用户 $(id -un) 无权切换到 ${ue_user}，请以 root 运行 unreal-run" >&2
  exit 1
fi

if [[ -n ${GITHUB_WORKSPACE:-} && -d ${GITHUB_WORKSPACE} ]]; then
  chown -R "${ue_user}:" "${GITHUB_WORKSPACE}"
fi

user_home=$(getent passwd "${ue_user}" | cut -d: -f6)
exec runuser -u "${ue_user}" -- env HOME="${user_home}" USER="${ue_user}" LOGNAME="${ue_user}" "$@"
