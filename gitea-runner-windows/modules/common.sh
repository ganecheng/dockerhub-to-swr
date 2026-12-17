#!/usr/bin/env bash
# 共享安装函数库 (Git Bash 版)：Web 下载封装、Node.js/Qwen Code CLI/fonttools/Noto Sans SC 字体/Gitea Runner/Flutter/7-Zip/Godot/.NET Framework 4.8 SDK/Emscripten SDK/Unreal Engine 工具链校验/Unreal 免费中文字体/Rust 安装
# 对应 Linux 版的 modules/common.sh
# VS Build Tools 和 NuGet 已由基础镜像 (windows) 提供，无需在此安装

set -exuo pipefail

# 封装 curl：统一超时和重试策略（与基础镜像 Dockerfile 一致）
function curl() {
  command curl -sSfL --connect-timeout 10 --max-time 300 --retry 3 --retry-all-errors "$@"
}

# 下载 Mozilla CA 证书包，供 Dart/Flutter TLS 验证使用
# Windows 容器根证书存储可能不完整，导致 Dart BoringSSL 验证失败 (CERTIFICATE_VERIFY_FAILED)
# 目标路径通过 SSL_CERT_FILE 环境变量指定 (由 Dockerfile.flutter ENV 设置)
function install_ca_certificates() {
  local cert_file=${SSL_CERT_FILE:-C:/opt/ssl/cacert.pem}
  local cert_dir
  cert_dir=$(dirname "$cert_file")

  echo ">>> Installing Mozilla CA certificates to $cert_file..."

  mkdir -p "$cert_dir"

  # 临时清除 SSL_CERT_FILE，避免 Git Bash 的 curl (OpenSSL) 尝试读取尚未下载的证书文件
  local saved_ssl_cert_file=${SSL_CERT_FILE:-}
  unset SSL_CERT_FILE
  curl "https://curl.se/ca/cacert.pem" -o "$cert_file"
  export SSL_CERT_FILE=$saved_ssl_cert_file

  # 验证下载的文件大小（Mozilla CA 包通常 > 200KB）
  local file_size
  file_size=$(wc -c < "$cert_file")
  if (( file_size < 100000 )); then
    echo "ERROR: cacert.pem download failed (size: ${file_size} bytes)" >&2
    exit 1
  fi

  echo ">>> CA certificates installed (${file_size} bytes)"
}

# 安装 Flutter SDK（仅启用 Windows 桌面构建）
# 参数: $1 - Flutter 版本号（必传，由 flutter.sh 从 ENV FLUTTER_VERSION 传入）
# 需要预先通过 Dockerfile ENV 设置 FLUTTER_VERSION、FLUTTER_ROOT 和 PATH
function install_flutter() {
  local version=${1:?}
  # Docker ENV 设置的是进程级环境变量，优先读取
  local flutter_root=${FLUTTER_ROOT:-C:/flutter}

  echo ">>> Installing Flutter $version to $flutter_root..."

  # 路径以正斜杠形式提供给 Windows 原生 git.exe，避免 bash 反斜杠转义陷阱；
  # Git Bash 会自动将 C:/... 路径作为 Windows 路径传递给 git.exe。
  git clone --depth 1 --branch "$version" https://github.com/flutter/flutter.git "$flutter_root"
  git config --global --add safe.directory "$flutter_root"

  flutter --version
  dart --disable-analytics
  flutter config --no-cli-animations --no-analytics \
    --no-enable-android --no-enable-web --no-enable-linux-desktop \
    --enable-windows-desktop --no-enable-fuchsia --no-enable-custom-devices \
    --no-enable-ios --no-enable-macos-desktop
  flutter precache --windows

  # 清理示例和开发文档（节省 ~200MB）
  rm -rf \
    "$flutter_root/examples" \
    "$flutter_root/dev"

  flutter doctor -v
  echo ">>> Flutter $version installed"
}

# 安装 Node.js（GitHub Actions 运行时依赖）
# 参数: $1 - Node.js 版本号（必传，由 setup.sh 从 ENV NODE_VERSION 传入）
# 安装路径: 通过 NODE_HOME 环境变量指定 (默认 C:/Program Files/nodejs)
function install_node() {
  local version=${1:?}
  local arch
  arch=$(uname -m)
  local node_arch
  case "$arch" in
    x86_64|amd64)  node_arch="x64" ;;
    aarch64|arm64) node_arch="arm64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac

  local node_home=${NODE_HOME:-C:/Program Files/nodejs}
  local tmp_dir=C:/tmp/node-install

  echo ">>> Installing Node.js $version ($node_arch) to $node_home..."

  mkdir -p "$tmp_dir"
  curl "https://nodejs.org/dist/v${version}/node-v${version}-win-${node_arch}.zip" -o "$tmp_dir/node.zip"

  # 使用 PowerShell 解压 zip（Git Bash 自带的 GNU tar 不支持 zip 格式）
  pwsh -NoProfile -Command "Expand-Archive -Path '$tmp_dir/node.zip' -DestinationPath '$tmp_dir/extracted' -Force"

  mkdir -p "$node_home"
  cp -r "$tmp_dir/extracted/node-v${version}-win-${node_arch}/"* "$node_home/"
  rm -rf "$tmp_dir"

  echo ">>> Node.js $version installed:"
  "$node_home/node.exe" --version
  "$node_home/npm.cmd" --version
}

# 安装 Qwen Code CLI（npm 全局安装）
# 参数: $1 - Qwen Code 版本号（必传，由 setup.sh 从 ENV QWEN_CODE_VERSION 传入）
# 全局安装目录: 通过 NPM_GLOBAL_HOME 环境变量指定 (默认 C:/opt/npm)
function install_qwen_code() {
  local version=${1:?}
  local node_home=${NODE_HOME:-C:/Program Files/nodejs}
  local npm_global_home=${NPM_GLOBAL_HOME:-C:/opt/npm}

  echo ">>> Installing Qwen Code $version to $npm_global_home..."

  # npm 在 Windows 的默认全局前缀为 %APPDATA%\npm（不在 PATH 中），显式指定前缀以便 qwen 可直接调用
  NPM_CONFIG_PREFIX="$npm_global_home" "$node_home/npm.cmd" install -g "@qwen-code/qwen-code@${version}"

  echo ">>> Qwen Code $version installed:"
  "$npm_global_home/qwen.cmd" --version
}

# 安装 Sculta（原 Forma，无头 3D 建模 CLI，npm 全局安装 WASM 版）
# 参数: $1 - Sculta 版本号（必传，由 setup.sh 从 ENV SCULTA_VERSION 传入）
# 全局安装目录: 通过 NPM_GLOBAL_HOME 环境变量指定 (默认 C:/opt/npm)
# 说明: 上游 GitHub Releases 只发布 Linux musl 二进制，Windows 侧改用 npm 包
#       sculta-3d（WASM 实现，依赖 Node.js >= 18）；包内同时提供 sculta / sculta-3d /
#       sculta-mcp / sculta-3d-mcp 四个命令，命令名与 Linux 版一致
function install_sculta() {
  local version=${1:?}
  local node_home=${NODE_HOME:-C:/Program Files/nodejs}
  local npm_global_home=${NPM_GLOBAL_HOME:-C:/opt/npm}

  echo ">>> Installing Sculta $version to $npm_global_home..."

  # npm 在 Windows 的默认全局前缀为 %APPDATA%\npm（不在 PATH 中），显式指定前缀以便 sculta 可直接调用
  NPM_CONFIG_PREFIX="$npm_global_home" "$node_home/npm.cmd" install -g "sculta-3d@${version}"

  echo ">>> Sculta $version installed:"
  "$npm_global_home/sculta.cmd" --version
}

# 安装 fonttools（中文字体子集化脚本依赖）：
# 预装后 job 内的 `pip install fonttools` 直接命中已安装版本，不再联网下载
# 参数: $1 - fonttools 版本号（必传，由 setup.sh 从 ENV FONTTOOLS_VERSION 传入）
function install_fonttools() {
  local version=${1:?}

  echo ">>> Installing fonttools $version..."
  python -m pip install --no-cache-dir --disable-pip-version-check "fonttools==${version}"
  python -c 'import fontTools; print("fontTools", fontTools.version)'

  echo ">>> fonttools $version installed"
}

# 安装 Noto Sans SC 源字体到系统字体目录并注册
# 参数: $1 - noto-cjk 仓库 tag（必传，由 setup.sh 从 ENV NOTO_CJK_VERSION 传入）
# 字体子集脚本按 %WINDIR%\Fonts\NotoSansSC-Regular.otf 查找系统字体
function install_noto_sans_sc_font() {
  local version=${1:?}
  local fonts_dir=/c/Windows/Fonts
  local font_path="$fonts_dir/NotoSansSC-Regular.otf"

  echo ">>> Installing Noto Sans SC ($version) to $font_path..."
  mkdir -p "$fonts_dir"
  command curl -sSfL --connect-timeout 10 --max-time 600 --retry 3 --retry-all-errors \
    "https://raw.githubusercontent.com/notofonts/noto-cjk/${version}/Sans/SubsetOTF/SC/NotoSansSC-Regular.otf" \
    -o "$font_path"

  local file_size
  file_size=$(wc -c < "$font_path")
  if (( file_size < 1000000 )); then
    echo "ERROR: NotoSansSC-Regular.otf download failed (size: ${file_size} bytes)" >&2
    exit 1
  fi

  # 注册到系统字体表，供按字体名查找的 Windows 程序使用
  # Git Bash(MSYS) 会把 /v、/t、/d、/f 当作盘符路径转换（/v → V:/），
  # 导致 reg.exe 报 Invalid syntax，必须用 MSYS_NO_PATHCONV=1 关掉转换
  MSYS_NO_PATHCONV=1 reg add 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' \
    /v 'Noto Sans SC Regular (OpenType)' /t REG_SZ /d NotoSansSC-Regular.otf /f > /dev/null

  echo ">>> Noto Sans SC installed (${file_size} bytes)"
}

# 安装 Unreal Engine 项目用的免费中文字体（Noto Sans SC Medium/Bold + Noto Serif SC Regular/Bold）
# 基础镜像已预装 Noto Sans SC Regular，这里补齐多字重与宋体，供 UE 项目界面（Slate）使用
# 参数: $1 - Noto Sans SC 版本号（noto-cjk tag，如 Sans2.004）
#       $2 - Noto Serif SC 版本号（noto-cjk tag，如 Serif2.003）
# 安装路径: C:\Windows\Fonts（与基础镜像 Noto Sans SC Regular 同目录）并注册系统字体
function install_unreal_chinese_fonts() {
  local sans_version=${1:?}
  local serif_version=${2:?}
  local fonts_dir=/c/Windows/Fonts
  mkdir -p "$fonts_dir"

  local entries=(
    "NotoSansSC-Medium.otf|Sans|${sans_version}|Noto Sans SC Medium (OpenType)"
    "NotoSansSC-Bold.otf|Sans|${sans_version}|Noto Sans SC Bold (OpenType)"
    "NotoSerifSC-Regular.otf|Serif|${serif_version}|Noto Serif SC Regular (OpenType)"
    "NotoSerifSC-Bold.otf|Serif|${serif_version}|Noto Serif SC Bold (OpenType)"
  )

  echo ">>> Installing Unreal Chinese fonts (Sans ${sans_version}, Serif ${serif_version})..."
  local entry font_file family version registry_name font_path url file_size
  for entry in "${entries[@]}"; do
    IFS='|' read -r font_file family version registry_name <<< "$entry"
    font_path="${fonts_dir}/${font_file}"
    if [[ ! -s "$font_path" ]]; then
      url="https://raw.githubusercontent.com/notofonts/noto-cjk/${version}/${family}/SubsetOTF/SC/${font_file}"
      command curl -sSfL --connect-timeout 10 --max-time 600 --retry 3 --retry-all-errors \
        "$url" -o "$font_path"
    fi
    file_size=$(wc -c < "$font_path")
    if (( file_size < 1000000 )); then
      echo "ERROR: ${font_file} download failed (size: ${file_size} bytes)" >&2
      exit 1
    fi

    # 注册到系统字体表，供按字体名查找的 Windows 程序与 UE 使用
    MSYS_NO_PATHCONV=1 reg add 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' \
      /v "$registry_name" /t REG_SZ /d "$font_file" /f > /dev/null
    MSYS_NO_PATHCONV=1 reg query 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' \
      /v "$registry_name" > /dev/null
  done

  # Noto Sans SC Regular 由基础镜像提供，这里只校验存在
  if [[ ! -s "${fonts_dir}/NotoSansSC-Regular.otf" ]]; then
    echo "ERROR: 基础镜像缺少 Noto Sans SC Regular: C:\\Windows\\Fonts\\NotoSansSC-Regular.otf" >&2
    exit 1
  fi

  echo ">>> Unreal Chinese fonts installed: NotoSansSC (Regular/Medium/Bold), NotoSerifSC (Regular/Bold)"
}

# 安装 Gitea Runner
# 参数: $1 - Gitea Runner 版本号（必传，由 setup.sh 从 ENV GITEA_RUNNER_VERSION 传入）
# 安装路径: 通过 GITEA_RUNNER_HOME 环境变量指定 (默认 C:/opt/bin)
function install_gitea_runner() {
  local version=${1:?}
  local arch
  arch=$(uname -m)
  local runner_arch
  case "$arch" in
    x86_64|amd64)  runner_arch="amd64" ;;
    aarch64|arm64) runner_arch="arm64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac

  local runner_home=${GITEA_RUNNER_HOME:-C:/opt/bin}

  echo ">>> Installing Gitea Runner $version ($runner_arch) to $runner_home..."

  mkdir -p "$runner_home"
  curl "https://gitea.com/gitea/runner/releases/download/v${version}/gitea-runner-${version}-windows-${runner_arch}.exe" -o "$runner_home/gitea-runner.exe"

  echo ">>> Gitea Runner $version installed:"
  "$runner_home/gitea-runner.exe" --version
}

# 安装 GitHub CLI (gh)
# 参数: $1 - gh 版本号（必传，由 setup.sh 从 ENV GH_VERSION 传入）
# 安装路径: ${GITEA_RUNNER_HOME:-C:/opt/bin}（该目录已由 Dockerfile 追加到机器级 PATH）
function install_github_cli() {
  local version=${1:?}
  local arch
  arch=$(uname -m)
  local gh_arch
  case "$arch" in
    x86_64|amd64)  gh_arch="amd64" ;;
    aarch64|arm64) gh_arch="arm64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac

  local bin_dir=${GITEA_RUNNER_HOME:-C:/opt/bin}
  bin_dir=${bin_dir//\\//}
  local tmp_dir=C:/tmp/gh-install

  echo ">>> Installing GitHub CLI $version ($gh_arch) to $bin_dir..."
  mkdir -p "$tmp_dir" "$bin_dir"
  curl "https://github.com/cli/cli/releases/download/v${version}/gh_${version}_windows_${gh_arch}.zip" -o "$tmp_dir/gh.zip"

  # 使用 PowerShell 解压 zip（Git Bash 自带的 GNU tar 不支持 zip 格式）
  pwsh -NoProfile -Command "Expand-Archive -Path '$tmp_dir/gh.zip' -DestinationPath '$tmp_dir/extracted' -Force"

  # 压缩包内路径形如 bin/gh.exe，直接定位而不写死层级
  local gh_exe
  gh_exe=$(find "$tmp_dir/extracted" -type f -name gh.exe | head -n 1)
  if [[ -z "$gh_exe" ]]; then
    echo "ERROR: gh.exe not found in archive" >&2
    exit 1
  fi
  cp "$gh_exe" "$bin_dir/gh.exe"
  rm -rf "$tmp_dir"

  echo ">>> GitHub CLI $version installed:"
  "$bin_dir/gh.exe" --version
}

# 安装 Gitea CLI (tea)
# 参数: $1 - tea 版本号（必传，由 setup.sh 从 ENV TEA_VERSION 传入）
# 安装路径: ${GITEA_RUNNER_HOME:-C:/opt/bin}（该目录已由 Dockerfile 追加到机器级 PATH）
function install_gitea_cli() {
  local version=${1:?}
  local arch
  arch=$(uname -m)
  local tea_arch
  case "$arch" in
    x86_64|amd64)  tea_arch="amd64" ;;
    aarch64|arm64) tea_arch="arm64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac

  local bin_dir=${GITEA_RUNNER_HOME:-C:/opt/bin}
  bin_dir=${bin_dir//\\//}

  echo ">>> Installing Gitea CLI $version ($tea_arch) to $bin_dir..."
  mkdir -p "$bin_dir"
  curl "https://gitea.com/gitea/tea/releases/download/v${version}/tea-${version}-windows-${tea_arch}.exe" -o "$bin_dir/tea.exe"

  echo ">>> Gitea CLI $version installed:"
  "$bin_dir/tea.exe" --version
}

# 安装 7-Zip（job 内的 "7z x" 依赖它；Git Bash 里不带 .exe 也能直接调用）
# 安装目录 C:\Program Files\7-Zip 由 Dockerfile.godot / Dockerfile.unreal 追加到机器级 PATH，
# 这里同时 export 到当前进程，供后续安装步骤（解压 Godot/tpz zip）直接使用。
function install_7zip() {
  local seven_zip_home="C:/Program Files/7-Zip"

  echo ">>> Installing 7-Zip..."
  choco install 7zip -y --no-progress
  # 机器级 PATH 用 Windows 形式，Git Bash 进程内的 PATH 必须是 POSIX 形式，否则 bash 解析不到
  export PATH="$PATH:$(cygpath -u "$seven_zip_home")"

  local seven_zip_exe="$seven_zip_home/7z.exe"
  if [[ ! -x "$seven_zip_exe" ]]; then
    # chocolatey 若改用 shim 方式安装，7z 会落在 chocolatey\bin 下
    seven_zip_exe=$(command -v 7z || true)
  fi
  if [[ -z "$seven_zip_exe" || ! -x "$seven_zip_exe" ]]; then
    echo "ERROR: 7z.exe not found after choco install" >&2
    exit 1
  fi

  echo ">>> 7-Zip installed:"
  # 用 "7z i" 打印版本信息（无参数直接调用在 set -o pipefail 下不够稳妥）
  "$seven_zip_exe" i | sed -n '1,2p'
}

# 安装 Godot 编辑器（Windows 桌面版，供 job 内的 headless 导入/导出复用）
# 参数: $1 - Godot 版本号 (如 4.8，对应上游 tag 4.8-stable)
# 安装路径: ${GODOT_HOME:-C:/opt/godot}，并在 ${GITEA_RUNNER_HOME:-C:/opt/bin} 生成 godot 包装脚本
# 说明: _console.exe 是主程序的包装器，两者必须在同一目录并保持 "_console" 命名对应关系，
#       因此保留官方文件名，另用包装脚本提供与 Linux 版一致的 godot 命令。
function install_godot_editor() {
  local version=${1:?}
  local godot_home=${GODOT_HOME:-C:/opt/godot}
  godot_home=${godot_home//\\//}
  local bin_dir=${GITEA_RUNNER_HOME:-C:/opt/bin}
  bin_dir=${bin_dir//\\//}
  local tmp_dir=C:/tmp/godot-install

  echo ">>> Installing Godot ${version} editor (win64) to ${godot_home}..."
  mkdir -p "$tmp_dir" "$godot_home"
  curl "https://github.com/godotengine/godot/releases/download/${version}-stable/Godot_v${version}-stable_win64.exe.zip" -o "$tmp_dir/godot.zip"
  7z x -y "$tmp_dir/godot.zip" -o"$godot_home" > /dev/null
  rm -rf "$tmp_dir"

  mkdir -p "$bin_dir"
  cat > "$bin_dir/godot" <<EOF
#!/usr/bin/env bash
exec "${godot_home}/Godot_v${version}-stable_win64_console.exe" "\$@"
EOF
  chmod +x "$bin_dir/godot"

  echo ">>> Godot ${version} installed:"
  "$bin_dir/godot" --version
}

# 安装 Godot 导出模板（只保留 Web 与 Windows 桌面平台）
# 参数: $1 - Godot 版本号 (必填)
# 安装路径: ${GODOT_EXPORT_TEMPLATES_DIR:-%APPDATA%\Godot\export_templates}\{version}.stable
# 说明: 模板包 1.28 GiB（全平台），仅保留 Web 与全部 Windows 架构（32/64 位、arm64）后约 683 MiB；
#       目录名必须严格等于 {version}.stable，Godot 按该目录名查找模板。
function install_godot_export_templates() {
  local version=${1:?}
  local templates_root=${GODOT_EXPORT_TEMPLATES_DIR:-${APPDATA:-C:/Users/ContainerAdministrator/AppData/Roaming}/Godot/export_templates}
  # APPDATA 是 Windows 反斜杠形式，转成正斜杠后才能被 Git Bash 的文件工具正确解析
  templates_root=${templates_root//\\//}
  local tmp_dir=C:/tmp/godot-install

  echo ">>> Installing Godot ${version} export templates to ${templates_root}..."
  mkdir -p "$tmp_dir"
  # 模板包 1.28 GiB，curl 封装里的 --max-time 300 会中途掐断，这里单独放宽到 30 分钟
  command curl -sSfL --connect-timeout 10 --max-time 1800 --retry 3 --retry-all-errors \
    "https://github.com/godotengine/godot/releases/download/${version}-stable/Godot_v${version}-stable_export_templates.tpz" \
    -o "$tmp_dir/templates.tpz"
  7z x -y "$tmp_dir/templates.tpz" -o"$tmp_dir/unpacked" > /dev/null
  mkdir -p "$templates_root"
  rm -rf "$templates_root/${version}.stable"
  mv "$tmp_dir/unpacked/templates" "$templates_root/${version}.stable"
  rm -rf "$tmp_dir"

  # 只保留 Web 与 Windows 桌面模板，其余平台（android/ios/macos/linux，约 600 MiB）删除以控制镜像体积；
  # icudt_godot.dat 是导出时可能用到的 ICU 数据（约 5 MiB），一并保留
  find "$templates_root/${version}.stable" -maxdepth 1 -type f \
    ! -name 'version.txt' ! -name 'icudt_godot.dat' \
    ! -name 'web_*' ! -name 'windows_*' -delete

  echo ">>> Export templates installed:"
  ls -lh "$templates_root/${version}.stable"
}

# 按点分版本号比较：$1 >= $2 时返回 0（缺省位按 0 计，如 17.14 视为 17.14.0）
function version_ge() {
  local IFS=.
  local -a left=($1) right=($2)
  local i max=${#left[@]}
  if (( ${#right[@]} > max )); then
    max=${#right[@]}
  fi
  for ((i = 0; i < max; i++)); do
    local l=${left[i]:-0} r=${right[i]:-0}
    if (( l > r )); then
      return 0
    fi
    if (( l < r )); then
      return 1
    fi
  done
  return 0
}

# 安装 .NET Framework 4.8 SDK（Developer Pack：含 .NET Framework 4.8 SDK 与 targeting pack）
# UE 5.9 的工具链要求 VS 2022 附带 .NET Framework 4.8 SDK / targeting pack，基础镜像的
# VS Build Tools 未包含；Developer Pack 的安装器是 GUI 子系统程序，Chocolatey 的 dotnetfx
# 扩展会正确等待进程并处理 3010（已安装但需重启）等退出码，避免直接调用拿到空退出码误判。
function install_dotnet48_sdk() {
  local reference_assembly="/c/Program Files (x86)/Reference Assemblies/Microsoft/Framework/.NETFramework/v4.8/mscorlib.dll"

  echo ">>> Installing .NET Framework 4.8 SDK (Developer Pack)..."
  choco install netfx-4.8-devpack -y --no-progress

  # targeting pack：按 4.8 目标编译时使用的引用程序集
  if [[ ! -f "$reference_assembly" ]]; then
    echo "ERROR: .NET Framework 4.8 targeting pack 安装失败: $reference_assembly 不存在" >&2
    exit 1
  fi

  # SDK 工具（sn.exe/gacutil.exe 等）：Developer Pack 装到 Windows SDK 的 NETFX 4.8 Tools 目录
  local sdk_tools_dir
  sdk_tools_dir=$(find "/c/Program Files (x86)/Microsoft SDKs/Windows" -maxdepth 5 -type d -name 'NETFX 4.8 Tools' 2>/dev/null | head -n 1 || true)
  if [[ -z "$sdk_tools_dir" ]]; then
    echo "ERROR: .NET Framework 4.8 SDK 工具目录 (NETFX 4.8 Tools) 未找到" >&2
    exit 1
  fi

  echo ">>> .NET Framework 4.8 SDK installed:"
  echo "    targeting pack: $reference_assembly"
  echo "    sdk tools: $sdk_tools_dir"
}

# 预热 Emscripten sysroot 系统库缓存（避免每个临时 Runner 容器现场重编约 200s+）
# 说明: em++ 默认把系统库编译到 upstream/emscripten/cache/sysroot；
#       这里用 UE 5.9 Wasm Shipping 链接的同类参数（wasm64 + pthread + wasmfs + emmalloc）
#       执行一次最小链接，把 sysroot 库固化进镜像层
function prewarm_emsdk_sysroot() {
  local emsdk_root=${1:?}
  local emsdk_root_win=${emsdk_root//\//\\}
  local lib_dir="${emsdk_root}/upstream/emscripten/cache/sysroot/lib/wasm64-emscripten"
  local lib_dir_win="${emsdk_root_win}\\upstream\\emscripten\\cache\\sysroot\\lib\\wasm64-emscripten"
  local warm_dir="${emsdk_root}/.sysroot-prewarm"

  echo ">>> Prewarming Emscripten sysroot libraries (wasm64 + pthread + wasmfs)..."
  rm -rf "$warm_dir"
  mkdir -p "$warm_dir"
  cat > "${warm_dir}/prewarm.cpp" <<'EOF'
#include <cstdio>

int main()
{
    std::puts("sysroot prewarm");
    return 0;
}
EOF

  (
    cd "$emsdk_root"
    source ./emsdk_env.sh > /dev/null
    unset EM_CACHE
    cd "$warm_dir"
    em++ -O1 -m64 -pthread \
      -sPROXY_TO_PTHREAD \
      -sPTHREAD_POOL_SIZE=4 \
      -sALLOW_MEMORY_GROWTH=1 \
      -sWASMFS=1 \
      -sFORCE_FILESYSTEM=1 \
      -sMALLOC=emmalloc \
      -sEXIT_RUNTIME=1 \
      -sMEMORY64=2 \
      prewarm.cpp -o prewarm.js
  )

  local required=(
    crt1_proxy_main.o
    crtbegin-mt.o
    libal.a
    libc++-mt-noexcept.a
    libc++abi-mt-noexcept.a
    libc-mt.a
    libclang_rt.builtins-mt.a
    libemmalloc-mt.a
    libGL-mt-getprocaddr.a
    libhtml5.a
    libsockets-mt.a
    libstubs.a
    libwasmfs-mt.a
  )
  local f
  for f in "${required[@]}"; do
    if [[ ! -s "${lib_dir}/${f}" ]]; then
      echo "ERROR: Emscripten sysroot 预热缺少 ${f}（${lib_dir_win}）" >&2
      exit 1
    fi
  done

  rm -rf "$warm_dir"
  echo ">>> Emscripten sysroot prewarmed: ${lib_dir_win}"
}

# 安装 Emscripten SDK（Unreal Engine HTML5/Web 打包的 Wasm 工具链）
# 参数: $1 - emsdk 版本号（须与引擎 Wasm SDK 要求的 MainVersion 一致，如 6.0.10）
# 安装路径: ${WASM_EMSDK_ROOT:-C:/opt/emsdk}
# 说明: emscripten-releases 的压缩包用 Python tarfile/zipfile 解压，不依赖 7-Zip；
#       用 core.autocrlf=false 克隆，避免 Git Bash 下脚本带 CRLF 无法执行
function install_emsdk() {
  local version=${1:?}
  local emsdk_root=${WASM_EMSDK_ROOT:-C:/opt/emsdk}
  emsdk_root=${emsdk_root//\\//}
  emsdk_root=${emsdk_root%/}

  echo ">>> Installing Emscripten SDK ${version} to ${emsdk_root}..."
  rm -rf "$emsdk_root"
  mkdir -p "$(dirname "$emsdk_root")"
  git -c core.autocrlf=false clone --depth 1 --branch "$version" \
    https://github.com/emscripten-core/emsdk.git "$emsdk_root"

  (
    cd "$emsdk_root"
    ./emsdk install "$version"
    ./emsdk activate "$version"
  )

  # 冒烟测试：加载激活后的环境并校验 emcc 版本号与目标一致
  echo ">>> Verifying Emscripten SDK ${version}..."
  local emcc_output emcc_version
  emcc_output=$(
    cd "$emsdk_root"
    source ./emsdk_env.sh > /dev/null
    emcc --version
  )
  emcc_version=${emcc_output%%$'\n'*}
  echo ">>> ${emcc_version}"
  if [[ "${emcc_version}" != *"${version}"* ]]; then
    echo "ERROR: emcc 版本与目标不一致（期望 ${version}）: ${emcc_version}" >&2
    exit 1
  fi

  prewarm_emsdk_sysroot "$emsdk_root"

  # 清理 git 元数据与下载缓存（emsdk 运行期不再需要）
  rm -rf "$emsdk_root/.git" "$emsdk_root/downloads"

  echo ">>> Emscripten SDK ${version} installed"
}

# 校验基础镜像的 VS Build Tools 满足 Unreal Engine 5.9 最低要求，不满足则构建失败，
# 避免 job 内 UBT 编译时才报错。要求来源：Epic 文档「Setting Up Visual Studio Development
# Environment for C++ Projects」；5.9 版文档页（标注推荐 VS 2026）的阈值上网核对受限，
# 这里先沿用 5.8 列的 VS 2022 ≥ 17.14、MSVC ≥ 14.38、Windows SDK ≥ 10.0.22621.0，
# 升级基础镜像时须按 5.9 表格重新核对。
# 新版 .NET SDK 与 clang 工具链随引擎（Installed Build / Setup.bat）下发，这里不另行安装
function verify_unreal_toolchain() {
  local vswhere="/c/Program Files (x86)/Microsoft Visual Studio/Installer/vswhere.exe"
  local vs_version vs_dir
  vs_version=$("$vswhere" -products '*' -all -property installationVersion | head -n 1 | tr -d '\r')
  vs_dir=$("$vswhere" -products '*' -all -property installationPath | head -n 1 | tr -d '\r')
  vs_dir=$(cygpath -u "$vs_dir")

  # VC/Auxiliary/Build/Microsoft.VCToolsVersion.default.txt 记录默认 MSVC 工具集版本（如 14.44.35207）
  local msvc_version
  msvc_version=$(tr -d '\r' < "${vs_dir}/VC/Auxiliary/Build/Microsoft.VCToolsVersion.default.txt")

  # Include 下的目录名即已安装的 Windows SDK 版本，取最高者
  local sdk_version=0 dir
  for dir in "/c/Program Files (x86)/Windows Kits/10/Include/"*/; do
    dir=${dir%/}
    if version_ge "${dir##*/}" "${sdk_version}"; then
      sdk_version=${dir##*/}
    fi
  done

  echo ">>> VS ${vs_version}, MSVC ${msvc_version}, Windows SDK ${sdk_version}"
  if ! version_ge "${vs_version}" 17.14; then
    echo "ERROR: UE 5.9 要求 VS 2022 >= 17.14，当前为 ${vs_version}" >&2
    exit 1
  fi
  if ! version_ge "${msvc_version}" 14.38; then
    echo "ERROR: UE 5.9 要求 MSVC >= 14.38，当前为 ${msvc_version}" >&2
    exit 1
  fi
  if ! version_ge "${sdk_version}" 10.0.22621.0; then
    echo "ERROR: UE 5.9 要求 Windows SDK >= 10.0.22621.0，当前为 ${sdk_version}" >&2
    exit 1
  fi
}

# 架构检测：rustup 的 Windows 发行包命名
function detect_rust_arch() {
  local arch
  arch=$(uname -m)
  case "$arch" in
    x86_64|amd64)  echo "x86_64" ;;
    aarch64|arm64) echo "aarch64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac
}

# 安装 Rust 工具链（rustup + 指定版本 + rustfmt/clippy）
# 参数: $1 - Rust 版本号（如 1.96.0）
# 安装路径: RUSTUP_HOME / CARGO_HOME，由 Dockerfile ENV 指定
function install_rust_toolchain() {
  local version=${1:?}
  local rust_arch
  rust_arch=$(detect_rust_arch)
  local cargo_home=${CARGO_HOME:?CARGO_HOME is required}
  cargo_home=${cargo_home//\\//}
  local rustup_home=${RUSTUP_HOME:?RUSTUP_HOME is required}
  rustup_home=${rustup_home//\\//}
  local tmp_dir=C:/tmp/rust-install

  echo ">>> Installing Rust ${version} (${rust_arch}) to ${CARGO_HOME}..."

  mkdir -p "$tmp_dir" "$cargo_home" "$rustup_home"
  curl "https://static.rust-lang.org/rustup/dist/${rust_arch}-pc-windows-msvc/rustup-init.exe" -o "$tmp_dir/rustup-init.exe"
  "$tmp_dir/rustup-init.exe" -y --no-modify-path \
    --default-host "${rust_arch}-pc-windows-msvc" \
    --default-toolchain "$version" \
    --profile minimal \
    -c rustfmt -c clippy
  rm -rf "$tmp_dir"

  # rustup 默认用 symlink/hardlink 创建 cargo/rustc 等代理；Windows 容器层导入
  # （hcsshim ImportLayer 0x3）对这类链接不稳定，统一替换成 rustup.exe 的独立副本。
  # rustup 按 argv[0] 分发，副本与链接行为一致。
  local bin_dir
  bin_dir="$(cygpath -u "$cargo_home")/bin"
  local rustup_exe="$bin_dir/rustup.exe"
  if [[ ! -f "$rustup_exe" ]]; then
    echo "ERROR: 未找到 rustup.exe: $rustup_exe" >&2
    exit 1
  fi
  local proxy
  for proxy in "$bin_dir"/*.exe; do
    [[ "$proxy" == "$rustup_exe" ]] && continue
    rm -f "$proxy"
    cp -f "$rustup_exe" "$proxy"
  done

  # rustup 下载缓存与临时目录不参与运行，清掉以减小层体积
  rm -rf "$(cygpath -u "$rustup_home")/downloads" "$(cygpath -u "$rustup_home")/tmp"

  # rustup-init 依据 RUSTUP_HOME / CARGO_HOME 落盘；安装后把 cargo 加入当前进程 PATH
  export PATH="$bin_dir:${PATH}"

  echo ">>> Rust ${version} installed:"
  rustc -vV
  cargo -V
  rustfmt -V
  clippy-driver -V
}

# Git Bash 的 /usr/bin/link.exe 会遮蔽 MSVC 的 link.exe，cargo 链接阶段会选错；
# 在运行 cargo 前把 MSVC 的 Hostx64\x64 目录提到 PATH 最前，并显式指定 linker。
function prepend_msvc_linker_path() {
  local vc_dir=${VCToolsInstallDir:-}
  if [[ -z "$vc_dir" ]]; then
    echo "ERROR: VCToolsInstallDir 未设置，无法定位 MSVC 链接器" >&2
    exit 1
  fi
  vc_dir=${vc_dir//\\//}
  vc_dir=${vc_dir%/}

  local msvc_bin
  msvc_bin="$(cygpath -u "$vc_dir")/bin/Hostx64/x64"
  if [[ ! -f "$msvc_bin/link.exe" ]]; then
    echo "ERROR: 未找到 MSVC link.exe: $msvc_bin/link.exe" >&2
    exit 1
  fi

  export PATH="$msvc_bin:$PATH"
  export CARGO_TARGET_X86_64_PC_WINDOWS_MSVC_LINKER="${vc_dir}/bin/Hostx64/x64/link.exe"
}

# 安装 cargo-packager（项目打包脚本检查该命令）
# 参数: $1 - cargo-packager 版本号（如 0.11.8）
function install_cargo_packager() {
  local version=${1:?}
  local cargo_home=${CARGO_HOME:?CARGO_HOME is required}
  cargo_home=${cargo_home//\\//}
  export PATH="$(cygpath -u "$cargo_home")/bin:${PATH}"
  prepend_msvc_linker_path

  echo ">>> Installing cargo-packager ${version}..."
  cargo install cargo-packager --version "$version" --locked

  echo ">>> cargo-packager ${version} installed:"
  cargo packager --version

  # cargo install 的临时构建目录可能残留，清掉避免层里出现长路径/硬链接
  local temp_root
  temp_root="$(cygpath -u "${LOCALAPPDATA:-C:/Users/ContainerAdministrator/AppData/Local}")/Temp"
  rm -rf "$temp_root"/cargo-install* 2>/dev/null || true

  # 清掉 cargo install 留下的索引与源码缓存，压缩镜像体积
  rm -rf "$(cygpath -u "$cargo_home")/registry" "$(cygpath -u "$cargo_home")/git"
}

# 预置 cargo-packager 的 NSIS 缓存（cargo packager 首次打包会从 GitHub 下载）
# 安装路径: %LOCALAPPDATA%\.cargo-packager\NSIS（cargo-packager 的 tools_path）
# 说明: 版本与文件布局对齐 cargo-packager 0.11.8；升级打包器时需同步核对
function install_nsis_cache() {
  local local_appdata=${LOCALAPPDATA:-C:/Users/ContainerAdministrator/AppData/Local}
  local nsis_root
  nsis_root="$(cygpath -u "${local_appdata//\\//}")/.cargo-packager/NSIS"
  local tmp_dir=C:/tmp/nsis-install
  local required_files=(
    makensis.exe
    Bin/makensis.exe
    Stubs/lzma-x86-unicode
    Stubs/lzma_solid-x86-unicode
    Plugins/x86-unicode/ApplicationID.dll
    Plugins/x86-unicode/nsis_tauri_utils.dll
    Include/MUI2.nsh
    Include/FileFunc.nsh
    Include/x64.nsh
    Include/nsDialogs.nsh
    Include/WinMessages.nsh
  )

  echo ">>> Pre-seeding cargo-packager NSIS cache to ${nsis_root}..."

  rm -rf "$nsis_root" "$tmp_dir"
  mkdir -p "$tmp_dir" "$nsis_root"

  curl "https://github.com/tauri-apps/binary-releases/releases/download/nsis-3.9/nsis-3.09.zip" -o "$tmp_dir/nsis.zip"
  pwsh -NoProfile -Command "Expand-Archive -Path 'C:/tmp/nsis-install/nsis.zip' -DestinationPath 'C:/tmp/nsis-install/nsis' -Force"
  cp -a "$tmp_dir/nsis/nsis-3.09/." "$nsis_root/"

  curl "https://github.com/tauri-apps/binary-releases/releases/download/nsis-plugins-v0/NSIS-ApplicationID.zip" -o "$tmp_dir/applicationid.zip"
  pwsh -NoProfile -Command "Expand-Archive -Path 'C:/tmp/nsis-install/applicationid.zip' -DestinationPath 'C:/tmp/nsis-install/applicationid' -Force"
  mkdir -p "$nsis_root/Plugins/x86-unicode"

  # cargo-packager 使用 ReleaseUnicode 版本；压缩包里还有 Debug/Release 等多个同名 DLL，
  # 不能直接 find 后覆盖复制，否则可能选中 Debug 版本
  local appid_dll="$tmp_dir/applicationid/ReleaseUnicode/ApplicationID.dll"
  if [[ ! -f "$appid_dll" ]]; then
    echo "ERROR: ApplicationID.dll (ReleaseUnicode) not found in archive" >&2
    exit 1
  fi
  cp -f "$appid_dll" "$nsis_root/Plugins/x86-unicode/ApplicationID.dll"

  curl "https://github.com/tauri-apps/nsis-tauri-utils/releases/download/nsis_tauri_utils-v0.2.1/nsis_tauri_utils.dll" \
    -o "$nsis_root/Plugins/x86-unicode/nsis_tauri_utils.dll"

  local file
  for file in "${required_files[@]}"; do
    if [[ ! -f "$nsis_root/$file" ]]; then
      echo "ERROR: NSIS 缓存缺少文件: $file" >&2
      exit 1
    fi
  done
  rm -rf "$tmp_dir"

  echo ">>> NSIS cache ready:"
  ls -lh "$nsis_root/makensis.exe" "$nsis_root/Stubs/lzma-x86-unicode" "$nsis_root/Plugins/x86-unicode/"
}

# 确保 Ninja 可用（项目工作流设置了 CMAKE_GENERATOR=Ninja；
# VS 自带的 Ninja 不一定在 PATH 上，缺失时通过 Chocolatey 安装）
function install_ninja() {
  echo ">>> Ensuring Ninja is available..."
  export PATH="$PATH:/c/ProgramData/chocolatey/bin"
  if ! command -v ninja >/dev/null 2>&1; then
    choco install ninja -y --no-progress
  fi
  ninja --version
}
