#!/usr/bin/env bash
# 下载 Unreal Engine Installed Build 归档并安装到 ${UE_ROOT}（Linux bash 与 Git Bash 通用）
# 引擎本体受 EULA 与账号授权限制无法预置在镜像中，job 需从组织内部制品库获取：
#   unreal-install
# 环境变量:
#   UE_INSTALLED_BUILD_URL      必填，归档地址（.zip / .tar / .tar.gz / .tgz / .tar.xz / .tar.zst），
#                               归档须为 Installed Build（根目录或单层目录下含 Engine/Build/Build.version）
#   UE_INSTALLED_BUILD_SHA256   可选，归档 SHA-256，提供时校验
#   UE_INSTALLED_BUILD_TOKEN    可选，作为 Authorization: Bearer 头发送给制品库
#   UE_ROOT                     安装目录，默认取镜像 ENV；已含 Build.version 时视为已安装直接返回
#   UE_VERSION                  期望的引擎主次版本（如 5.8），安装后与 Build.version 核对
#   UE_USER                     可选，Linux 下以 root 安装时把安装目录属主改为该用户
set -euo pipefail

: "${UE_INSTALLED_BUILD_URL:?需要设置 UE_INSTALLED_BUILD_URL（Installed Build 归档地址）}"
ue_root=${UE_ROOT:-/opt/unreal-engine}
ue_root=${ue_root//\\//}

# 读取 Build.version，输出 major.minor.patch
function engine_version() {
  grep -o '"\(Major\|Minor\|Patch\)Version": *[0-9]*' "$1" | grep -o '[0-9]*$' | paste -sd. -
}

marker=${ue_root}/Engine/Build/Build.version
if [[ -f ${marker} ]]; then
  echo ">>> Unreal Engine $(engine_version "${marker}") 已存在于 ${ue_root}，跳过安装"
  exit 0
fi

work_dir=$(dirname "${ue_root}")/.unreal-install.tmp
# 失败退出时清掉临时目录，避免数十 GB 的半成品占用临时 Runner 的磁盘
trap 'rm -rf "${work_dir}"' EXIT
archive=${work_dir}/$(basename "${UE_INSTALLED_BUILD_URL%%\?*}")
rm -rf "${work_dir}"
mkdir -p "${work_dir}/extract"

echo ">>> 下载 ${UE_INSTALLED_BUILD_URL} 到 ${archive} ..."
curl_args=(-fL --connect-timeout 10 -C -)
if [[ -n ${UE_INSTALLED_BUILD_TOKEN:-} ]]; then
  curl_args+=(-H "Authorization: Bearer ${UE_INSTALLED_BUILD_TOKEN}")
fi
# 归档可达数十 GB，不设单次总时长；失败时断点续传重试
for attempt in 1 2 3; do
  if curl "${curl_args[@]}" -o "${archive}" "${UE_INSTALLED_BUILD_URL}"; then
    break
  fi
  if [[ ${attempt} -ge 3 ]]; then
    echo "ERROR: 归档下载失败: ${UE_INSTALLED_BUILD_URL}" >&2
    exit 1
  fi
  echo ">>> 下载中断，续传重试 (${attempt}/3)..." >&2
  sleep 5
done

if [[ -n ${UE_INSTALLED_BUILD_SHA256:-} ]]; then
  echo "${UE_INSTALLED_BUILD_SHA256}  ${archive}" | sha256sum -c - >/dev/null
  echo ">>> SHA-256 校验通过"
fi

echo ">>> 解压归档到 ${work_dir}/extract ..."
# Git Bash 下 C:/... 路径含冒号，GNU tar 会把 "C:" 当作远程主机名而走 rsh，需 --force-local 强制按本地文件处理
case ${archive} in
  *.zip)
    if command -v unzip >/dev/null 2>&1; then
      unzip -q "${archive}" -d "${work_dir}/extract"
    else
      # Git Bash 不带 unzip，走镜像内 7-Zip
      7z x -y "${archive}" -o"${work_dir}/extract" > /dev/null
    fi
    ;;
  *.tar) tar --force-local -xf "${archive}" -C "${work_dir}/extract" ;;
  *.tar.gz|*.tgz) tar --force-local -xzf "${archive}" -C "${work_dir}/extract" ;;
  *.tar.xz) tar --force-local -xJf "${archive}" -C "${work_dir}/extract" ;;
  *.tar.zst) tar --force-local --zstd -xf "${archive}" -C "${work_dir}/extract" ;;
  *)
    echo "ERROR: 无法识别的归档格式: ${archive}" >&2
    exit 1
    ;;
esac

engine_root=
for candidate in "${work_dir}/extract" "${work_dir}/extract"/*/; do
  if [[ -f ${candidate}/Engine/Build/Build.version ]]; then
    engine_root=${candidate%/}
    break
  fi
done
if [[ -z ${engine_root} ]]; then
  echo "ERROR: 归档中未找到 Engine/Build/Build.version，不是 Installed Build" >&2
  exit 1
fi

echo ">>> 安装到 ${ue_root} ..."
rm -rf "${ue_root}"
mv "${engine_root}" "${ue_root}"
rm -rf "${work_dir}"

installed=$(engine_version "${marker}")
if [[ -n ${UE_VERSION:-} && ${installed%.*} != "${UE_VERSION}" ]]; then
  echo "ERROR: 引擎版本 ${installed%.*} 与 UE_VERSION=${UE_VERSION} 不一致，请检查归档或覆盖 UE_VERSION" >&2
  exit 1
fi
if [[ $(uname -s) == Linux && -n ${UE_USER:-} && $(id -u) -eq 0 ]]; then
  chown -R "${UE_USER}:" "${ue_root}"
fi

echo ">>> Unreal Engine ${installed} 已安装到 ${ue_root}"
if [[ $(uname -s) == Linux ]]; then
  echo ">>> 后续: unreal-run ${ue_root}/Engine/Build/BatchFiles/RunUAT.sh BuildCookRun -project=< uproject > ..."
else
  echo ">>> 后续: ${ue_root}/Engine/Build/BatchFiles/RunUAT.bat BuildCookRun -project=< uproject > ..."
fi
