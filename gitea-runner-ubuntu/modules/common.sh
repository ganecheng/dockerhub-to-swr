#!/usr/bin/env bash
# 共享安装函数库：架构检测、JDK/GraalVM/Maven/JMeter/Godot/Blender/Emscripten SDK/Unreal Engine/免费中文字体/Rust 安装
set -exuo pipefail

# 封装 curl：统一超时和重试策略（与基础镜像 Dockerfile 一致）
function curl() {
  command curl -sSfL --connect-timeout 10 --max-time 300 --retry 3 --retry-all-errors "$@"
}

# 按优先级依次尝试多个下载源，任一成功即返回
# 参数: $1 - 输出文件路径; 其余 - 候选 URL
function download_first_available() {
  local out=${1:?}
  shift
  local url
  for url in "$@"; do
    echo ">>> Downloading ${url}"
    if curl "$url" -o "$out"; then
      return 0
    fi
    echo ">>> WARNING: download failed, trying next source..." >&2
  done
  echo "ERROR: all sources failed" >&2
  return 1
}

# 架构检测：将 uname -m 映射为 JDK 下载所需的架构标识
function detect_jdk_arch() {
  local arch
  arch=$(uname -m)
  case "$arch" in
    x86_64)  echo "x64" ;;
    aarch64) echo "aarch64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac
}

# 安装 Eclipse Temurin (Adoptium) JDK
# 参数: $1 - JDK 主版本号 (如 21, 25)
# 安装路径: /opt/jdk-{version}
function install_temurin_jdk() {
  local version=${1:?}
  local jdk_arch
  jdk_arch=$(detect_jdk_arch)

  echo ">>> Installing Eclipse Temurin JDK ${version} (arch: ${jdk_arch})..."
  curl "https://api.adoptium.net/v3/binary/latest/${version}/ga/linux/${jdk_arch}/jdk/hotspot/normal/eclipse" -o /tmp/jdk.tar.gz
  mkdir -p "/opt/jdk-${version}"
  tar -xzf /tmp/jdk.tar.gz --strip-components=1 -C "/opt/jdk-${version}"
  rm -f /tmp/jdk.tar.gz

  echo ">>> JDK ${version} installed:"
  "/opt/jdk-${version}/bin/java" -version
}

# 安装 Oracle GraalVM JDK
# 参数: $1 - JDK 主版本号 (如 21, 25)
# 安装路径: /opt/graalvm-jdk-{version}
function install_graalvm_jdk() {
  local version=${1:?}
  local jdk_arch
  jdk_arch=$(detect_jdk_arch)

  echo ">>> Installing Oracle GraalVM JDK ${version} (arch: ${jdk_arch})..."

  # native-image 需要 C/C++ 编译器和开发头文件
  apt-get update
  apt-get install --no-install-recommends -y gcc g++ zlib1g-dev
  rm -rf /var/lib/apt/lists/*

  curl "https://download.oracle.com/graalvm/${version}/latest/graalvm-jdk-${version}_linux-${jdk_arch}_bin.tar.gz" -o /tmp/graalvm.tar.gz
  mkdir -p "/opt/graalvm-jdk-${version}"
  tar -xzf /tmp/graalvm.tar.gz --strip-components=1 -C "/opt/graalvm-jdk-${version}"
  rm -f /tmp/graalvm.tar.gz

  echo ">>> GraalVM JDK ${version} installed:"
  "/opt/graalvm-jdk-${version}/bin/java" -version
}

# 安装 Apache Maven
# 参数: $1 - Maven 版本号 (必填，由调用方脚本指定)
# 安装路径: /opt/maven
# 下载源: Maven 发行包同时发布到 Maven Central（内容不可变、历史版本永久保留），故优先取中央仓库；
#         官方 dlcdn 由 Fastly CDN 承载、速度最快，但只保留当前版本；archive.apache.org 作为完整归档兜底。
function install_maven() {
  local version=${1:?}

  echo ">>> Installing Apache Maven ${version}..."
  download_first_available /tmp/maven.tar.gz \
    "https://repo.maven.apache.org/maven2/org/apache/maven/apache-maven/${version}/apache-maven-${version}-bin.tar.gz" \
    "https://dlcdn.apache.org/maven/maven-3/${version}/binaries/apache-maven-${version}-bin.tar.gz" \
    "https://archive.apache.org/dist/maven/maven-3/${version}/binaries/apache-maven-${version}-bin.tar.gz"
  mkdir -p /opt/maven
  tar -xzf /tmp/maven.tar.gz --strip-components=1 -C /opt/maven
  rm -f /tmp/maven.tar.gz

  # 使用阿里云 Maven 镜像
  if [[ -f /tmp/settings.xml ]]; then
    cp /tmp/settings.xml /opt/maven/conf/settings.xml
  fi

  echo ">>> Maven ${version} installed:"
  /opt/maven/bin/mvn --version
}

# 安装 Apache JMeter
# 参数: $1 - JMeter 版本号 (必填，由调用方脚本指定)
# 安装路径: /opt/jmeter
# 下载源: JMeter 发行包未发布到 Maven Central，只能走 Apache 分发镜像；
#         官方 dlcdn 由 Fastly CDN 承载、速度最快但只保留当前版本，archive.apache.org 作为完整归档兜底。
function install_jmeter() {
  local version=${1:?}

  echo ">>> Installing Apache JMeter ${version}..."
  download_first_available /tmp/jmeter.tgz \
    "https://dlcdn.apache.org/jmeter/binaries/apache-jmeter-${version}.tgz" \
    "https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-${version}.tgz"
  mkdir -p /opt/jmeter
  tar -xzf /tmp/jmeter.tgz --strip-components=1 -C /opt/jmeter
  rm -f /tmp/jmeter.tgz

  echo ">>> JMeter ${version} installed:"
  /opt/jmeter/bin/jmeter --version
}

# 架构检测：将 uname -m 映射为 Godot 官方发行包的架构标识
function detect_godot_arch() {
  local arch
  arch=$(uname -m)
  case "$arch" in
    x86_64)  echo "x86_64" ;;
    aarch64) echo "arm64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac
}

# 安装 Godot 编辑器（供 job 内的 headless 导入/导出复用，免去每次下载 78 MB）
# 参数: $1 - Godot 版本号 (如 4.8，对应上游 tag 4.8-stable)
# 安装路径: ${GODOT_HOME:-/opt/godot}/{version}/godot，并软链到 /usr/local/bin/godot
# 说明: 官方 Linux 编辑器二进制的 DT_NEEDED 只有 libc/libm/libdl/libpthread/librt，
#       X11/Wayland/Vulkan/ALSA/PulseAudio 均为 dlopen 加载，故 --headless 导出无需图形/音频库；
#       若要运行不带 --headless 的 Godot（真实渲染），需另行安装 libgl1 libx11-6 等运行库。
function install_godot_editor() {
  local version=${1:?}
  local godot_arch
  godot_arch=$(detect_godot_arch)
  local godot_home=${GODOT_HOME:-/opt/godot}

  echo ">>> Installing Godot ${version} editor (arch: ${godot_arch})..."
  curl "https://github.com/godotengine/godot/releases/download/${version}-stable/Godot_v${version}-stable_linux.${godot_arch}.zip" -o /tmp/godot.zip
  rm -rf /tmp/godot-unpack
  unzip -q /tmp/godot.zip -d /tmp/godot-unpack
  mkdir -p "${godot_home}/${version}"
  mv "/tmp/godot-unpack/Godot_v${version}-stable_linux.${godot_arch}" "${godot_home}/${version}/godot"
  chmod +x "${godot_home}/${version}/godot"
  ln -sfn "${godot_home}/${version}/godot" /usr/local/bin/godot
  rm -rf /tmp/godot.zip /tmp/godot-unpack

  echo ">>> Godot ${version} installed:"
  godot --version
}

# 安装 Godot 导出模板（只保留 Web 与 Windows 桌面平台）
# 参数: $1 - Godot 版本号 (必填)
# 安装路径: ${GODOT_EXPORT_TEMPLATES_DIR:-$HOME/.local/share/godot/export_templates}/{version}.stable
# 说明: 模板包 1.28 GiB（全平台），仅保留 Web 与全部 Windows 架构（32/64 位、arm64）后约 683 MiB；
#       目录名必须严格等于 {version}.stable，Godot 按该目录名查找模板。
function install_godot_export_templates() {
  local version=${1:?}
  local templates_root=${GODOT_EXPORT_TEMPLATES_DIR:-${HOME}/.local/share/godot/export_templates}

  echo ">>> Installing Godot ${version} export templates to ${templates_root}..."
  # 模板包 1.28 GiB，curl 封装里的 --max-time 300 会中途掐断，这里单独放宽到 30 分钟
  command curl -sSfL --connect-timeout 10 --max-time 1800 --retry 3 --retry-all-errors \
    "https://github.com/godotengine/godot/releases/download/${version}-stable/Godot_v${version}-stable_export_templates.tpz" \
    -o /tmp/godot-templates.tpz
  rm -rf /tmp/godot-templates-unpack
  unzip -q /tmp/godot-templates.tpz -d /tmp/godot-templates-unpack
  mkdir -p "${templates_root}"
  rm -rf "${templates_root}/${version}.stable"
  mv /tmp/godot-templates-unpack/templates "${templates_root}/${version}.stable"
  rm -rf /tmp/godot-templates.tpz /tmp/godot-templates-unpack

  # 只保留 Web 与 Windows 桌面模板，其余平台（android/ios/macos/linux，约 600 MiB）删除以控制镜像体积；
  # icudt_godot.dat 是导出时可能用到的 ICU 数据（约 5 MiB），一并保留
  find "${templates_root}/${version}.stable" -maxdepth 1 -type f \
    ! -name 'version.txt' ! -name 'icudt_godot.dat' \
    ! -name 'web_*' ! -name 'windows_*' -delete

  echo ">>> Export templates installed:"
  ls -lh "${templates_root}/${version}.stable"
}

# 架构检测：Blender 官方 Linux 发行包只有 x86_64
function detect_blender_arch() {
  case "$(uname -m)" in
    x86_64)  echo "linux-x64" ;;
    *) echo "ERROR: Blender 未发布 $(uname -m) 架构的 Linux 发行包" >&2; exit 1 ;;
  esac
}

# 安装 Blender（官方预编译包，供 job 内以 -b 后台模式做资产处理）
# 参数: $1 - Blender 版本号 (如 5.3.1)
# 安装路径: ${BLENDER_HOME:-/opt/blender}/{version}，并软链到 /usr/local/bin/blender
# 说明: 官方包自带 Python 与大部分依赖，但仍动态链接系统的 X11/GL/glib 运行库，
#       由 install_unreal_system_deps 一并安装；下载后按官方 .sha256 校验完整性
function install_blender() {
  local version=${1:?}
  local blender_arch
  blender_arch=$(detect_blender_arch)
  local blender_home=${BLENDER_HOME:-/opt/blender}
  local release_dir="https://download.blender.org/release/Blender${version%.*}"
  local archive="blender-${version}-${blender_arch}.tar.xz"

  echo ">>> Installing Blender ${version} (${blender_arch}) to ${blender_home}/${version}..."
  mkdir -p /tmp/blender-unpack
  # 发行包约 350 MB，curl 封装里的 --max-time 300 会中途掐断，这里单独放宽到 30 分钟
  command curl -sSfL --connect-timeout 10 --max-time 1800 --retry 3 --retry-all-errors \
    "${release_dir}/${archive}" -o "/tmp/blender-unpack/${archive}"
  curl "${release_dir}/blender-${version}.sha256" -o /tmp/blender-unpack/blender.sha256
  (cd /tmp/blender-unpack && grep " ${archive}\$" blender.sha256 | sha256sum -c - >/dev/null)

  tar -xJf "/tmp/blender-unpack/${archive}" -C /tmp/blender-unpack
  rm -rf "${blender_home}/${version}"
  mkdir -p "${blender_home}"
  mv "/tmp/blender-unpack/blender-${version}-${blender_arch}" "${blender_home}/${version}"
  ln -sfn "${blender_home}/${version}/blender" /usr/local/bin/blender
  rm -rf /tmp/blender-unpack

  echo ">>> Blender ${version} installed:"
  blender --version
  # 后台模式冒烟测试：验证 X11/GL 运行库齐全（-b 不需要显示器）
  blender -b --python-expr "import bpy; print('Blender background OK', bpy.app.version_string)"
}

# 安装 Unreal Engine 在 Linux 上的系统依赖
# 包含三部分：运行库（X11/GL/字体/音频/CEF，编辑器与 commandlet 运行所需）、
# Blender 运行库、源码编译所需的 -dev 头文件（供 Setup.sh 之后从源码编译引擎）。
# Vulkan 装用户态驱动与 lavapipe 软件渲染，无 GPU 的 CI 容器也能用 -nullrhi 以外的 RHI 离屏渲染。
# 说明: UE 5.x 的 clang 工具链随 Installed Build / Setup.sh 下发，不依赖系统编译器
#       音频库用 t64 过渡后的实际包名 libasound2t64：Ubuntu 24.04 起 libasound2 变成
#       虚拟包，在 26.10 上由 libasound2t64 与 liboss4-salsa-asound2 共同提供，
#       apt 无法自动选定，必须写实际包名（libatk1.0-0 等只有一个提供者，可自动解析）
function install_unreal_system_deps() {
  echo ">>> Installing Unreal Engine system dependencies..."
  apt-get update
  apt-get install --no-install-recommends -y \
    libfontconfig1 libfreetype6 libglu1-mesa libsm6 libice6 \
    libxcomposite1 libxcursor1 libxi6 libxrandr2 libxrender1 libxss1 libxv1 \
    libxxf86vm1 libxfixes3 libxkbcommon0 \
    x11-xkb-utils xauth xfonts-base xkb-data \
    libasound2t64 libatk1.0-0 libatk-bridge2.0-0 libcups2 libcairo2 libnss3 libnspr4 \
    libpango-1.0-0 libpangocairo-1.0-0 \
    libgl1 libegl1 libgles2 libgl1-mesa-dri libvulkan1 vulkan-tools mesa-vulkan-drivers \
    libssl-dev libglib2.0-dev libfontconfig-dev libxi-dev libxxf86vm-dev libxrender-dev \
    libxfixes-dev libxcursor-dev libgl1-mesa-dev libunwind-dev libxrandr-dev \
    libsqlite3-dev libfreetype6-dev

  ldconfig -p | grep -E 'libGL\.so\.1|libEGL\.so\.1|libvulkan\.so\.1|libglib-2\.0\.so\.0' \
    || { echo "ERROR: UE 运行库缺失" >&2; exit 1; }
  rm -rf /var/cache/{apt,debconf} /var/lib/apt/lists/* /tmp/* /var/tmp/*
}

# 预热 Emscripten sysroot 系统库缓存（避免每个临时 Runner 容器现场重编约 200s+）
# 说明: em++ 默认把系统库编译到 upstream/emscripten/cache/sysroot；
#       这里用 UE 5.9 Wasm Shipping 链接的同类参数（wasm64 + pthread + wasmfs + emmalloc）
#       执行一次最小链接，把 sysroot 库固化进镜像层
function prewarm_emsdk_sysroot() {
  local emsdk_root=${1:?}
  local lib_dir="${emsdk_root}/upstream/emscripten/cache/sysroot/lib/wasm64-emscripten"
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
      echo "ERROR: Emscripten sysroot 预热缺少 ${f}（${lib_dir}）" >&2
      exit 1
    fi
  done

  rm -rf "$warm_dir"
  echo ">>> Emscripten sysroot prewarmed: ${lib_dir}"
}

# 安装 Emscripten SDK（Unreal Engine HTML5/Web 打包的 Wasm 工具链）
# 参数: $1 - emsdk 版本号（须与引擎 Wasm SDK 要求的 MainVersion 一致，如 6.0.10）
#       $2 - (可选) 目录所有者用户名；非 root 运行 UE 时需把 emsdk 交给该用户，
#            否则 emcc 写内嵌 cache（upstream/emscripten/cache）会因权限不足失败
# 安装路径: ${WASM_EMSDK_ROOT:-/opt/emsdk}
function install_emsdk() {
  local version=${1:?}
  local owner=${2:-}
  local emsdk_root=${WASM_EMSDK_ROOT:-/opt/emsdk}
  emsdk_root=${emsdk_root%/}

  echo ">>> Installing Emscripten SDK ${version} to ${emsdk_root}..."
  rm -rf "$emsdk_root"
  mkdir -p "$(dirname "$emsdk_root")"
  git clone --depth 1 --branch "$version" \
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

  # emcc 运行时会向 emsdk 目录下的内嵌 cache 写入缓存，须交给非 root 用户
  if [[ -n "${owner}" ]]; then
    chown -R "${owner}:" "$emsdk_root"
  fi

  echo ">>> Emscripten SDK ${version} installed"
}

# 安装 Unreal Engine 项目用的免费中文字体（Noto Sans SC Medium/Bold + Noto Serif SC Regular/Bold）
# 基础镜像已预装 Noto Sans SC Regular，这里补齐多字重与宋体，供 UE 项目界面（Slate）使用
# 参数: $1 - Noto Sans SC 版本号（noto-cjk tag，如 Sans2.004）
#       $2 - Noto Serif SC 版本号（noto-cjk tag，如 Serif2.003）
# 安装路径: /usr/local/share/fonts/opentype/noto/
function install_unreal_chinese_fonts() {
  local sans_version=${1:?}
  local serif_version=${2:?}
  local font_dir=/usr/local/share/fonts/opentype/noto
  install -d "$font_dir"

  local entries=(
    "NotoSansSC-Medium.otf|Sans|${sans_version}"
    "NotoSansSC-Bold.otf|Sans|${sans_version}"
    "NotoSerifSC-Regular.otf|Serif|${serif_version}"
    "NotoSerifSC-Bold.otf|Serif|${serif_version}"
  )

  echo ">>> Installing Unreal Chinese fonts (Sans ${sans_version}, Serif ${serif_version})..."
  local entry font_file family version url target file_size
  for entry in "${entries[@]}"; do
    IFS='|' read -r font_file family version <<< "$entry"
    target="${font_dir}/${font_file}"
    if [[ ! -s "$target" ]]; then
      url="https://raw.githubusercontent.com/notofonts/noto-cjk/${version}/${family}/SubsetOTF/SC/${font_file}"
      command curl -sSfL --connect-timeout 10 --max-time 600 --retry 3 --retry-all-errors \
        "$url" -o "$target"
    fi
    file_size=$(wc -c < "$target")
    if (( file_size < 1000000 )); then
      echo "ERROR: ${font_file} download failed (size: ${file_size} bytes)" >&2
      exit 1
    fi
  done

  # Noto Sans SC Regular 由基础镜像提供，这里只校验存在
  local regular="${font_dir}/NotoSansSC-Regular.otf"
  if [[ ! -s "$regular" ]]; then
    echo "ERROR: 基础镜像缺少 Noto Sans SC Regular: $regular" >&2
    exit 1
  fi

  fc-cache -f > /dev/null
  local required=(
    NotoSansSC-Regular.otf
    NotoSansSC-Medium.otf
    NotoSansSC-Bold.otf
    NotoSerifSC-Regular.otf
    NotoSerifSC-Bold.otf
  )
  for font_file in "${required[@]}"; do
    if ! fc-list : file | grep -Fq "${font_dir}/${font_file}"; then
      echo "ERROR: fontconfig 未发现字体 ${font_file}" >&2
      exit 1
    fi
  done
  echo ">>> Unreal Chinese fonts installed: ${required[*]}"
}

# 创建运行 Unreal Engine 的非 root 用户（UBT 与引擎在 Linux 上拒绝以 root 运行）
# 参数: $1 - 用户名（与 ENV UE_USER 一致）
# 说明: 允许该用户免密 sudo，源码目录下 Setup.sh 会用 sudo apt-get 补装依赖
function install_unreal_user() {
  local user=${1:?}

  if id -u "${user}" &>/dev/null; then
    echo ">>> User ${user} already exists, skipping..."
    return
  fi
  echo ">>> Creating user ${user} for running Unreal Engine tools..."
  useradd --create-home --shell /bin/bash "${user}"
  printf '%s ALL=(ALL) NOPASSWD:ALL\n' "${user}" > "/etc/sudoers.d/${user}"
  chmod 0440 "/etc/sudoers.d/${user}"
  id "${user}"
}

# 架构检测：rustup 发行包使用 uname 风格的架构名
function detect_rust_arch() {
  local arch
  arch=$(uname -m)
  case "$arch" in
    x86_64)  echo "x86_64" ;;
    aarch64) echo "aarch64" ;;
    *) echo "ERROR: Unsupported architecture: $arch" >&2; exit 1 ;;
  esac
}

# 安装 Rust 工具链（rustup + 指定版本 + rustfmt/clippy）
# 参数: $1 - Rust 版本号（如 1.96.0）
# 安装路径: RUSTUP_HOME / CARGO_HOME，由 Dockerfile ENV 指定
function install_rust_toolchain() {
  local version=${1:?}
  local cargo_home=${CARGO_HOME:-/opt/cargo}
  local rustup_home=${RUSTUP_HOME:-/opt/rustup}

  echo ">>> Installing Rust ${version} to ${cargo_home}..."
  mkdir -p "$cargo_home" "$rustup_home"
  export CARGO_HOME="$cargo_home"
  export RUSTUP_HOME="$rustup_home"

  curl "https://sh.rustup.rs" -o /tmp/rustup-init.sh
  sh /tmp/rustup-init.sh -y --no-modify-path \
    --default-toolchain "$version" \
    --profile minimal \
    -c rustfmt -c clippy
  rm -f /tmp/rustup-init.sh
  export PATH="${cargo_home}/bin:${PATH}"

  echo ">>> Rust ${version} installed:"
  rustc -vV
  cargo -V
  rustfmt -V
  clippy-driver -V
}

# 安装 cargo-xwin（MSVC 目标交叉编译，供 job 用 cargo xwin build 构建 Windows .exe）
# 参数: $1 - cargo-xwin 版本号（如 0.24.2）
# 依赖: 系统 clang（提供 clang-cl）与 lld（提供 lld-link）由 Dockerfile apt 层安装
# 说明: 预取 MSVC CRT 与 Windows SDK 到 XWIN_CACHE_DIR（默认 x86_64+aarch64 双架构），
#       job 内首次 cargo xwin build 不再回源微软服务器；升级 cargo-xwin 后缓存布局
#       若变化，由该函数重新预取
function install_cargo_xwin() {
  local version=${1:?}
  local cargo_home=${CARGO_HOME:-/opt/cargo}
  export CARGO_HOME="$cargo_home"
  export PATH="${cargo_home}/bin:${PATH}"

  echo ">>> Installing cargo-xwin ${version}..."
  cargo install cargo-xwin --version "$version" --locked

  # 预装 x86_64 与 aarch64 两个 MSVC 目标的 std，宿主端任一架构都能交叉编译 Windows
  rustup target add x86_64-pc-windows-msvc aarch64-pc-windows-msvc

  echo ">>> Pre-caching MSVC CRT & Windows SDK (x86_64 + aarch64)..."
  cargo xwin cache xwin

  echo ">>> cargo-xwin ${version} installed:"
  cargo xwin --version

  # 清掉 cargo install 留下的索引与源码缓存，压缩镜像体积
  rm -rf "$cargo_home/registry" "$cargo_home/git"
}

# 安装 cargo-packager（项目打包脚本检查该命令）
# 参数: $1 - cargo-packager 版本号（如 0.11.8）
function install_cargo_packager() {
  local version=${1:?}
  local cargo_home=${CARGO_HOME:-/opt/cargo}
  export CARGO_HOME="$cargo_home"
  export PATH="${cargo_home}/bin:${PATH}"

  echo ">>> Installing cargo-packager ${version}..."
  cargo install cargo-packager --version "$version" --locked

  echo ">>> cargo-packager ${version} installed:"
  cargo packager --version

  # 清掉 cargo install 留下的索引与源码缓存，压缩镜像体积
  rm -rf "$cargo_home/registry" "$cargo_home/git"
}

# 预置 cargo-packager 的 AppImage 工具缓存（首次打包会从 GitHub 下载）
# 安装路径: ${XDG_CACHE_HOME:-$HOME/.cache}/.cargo-packager/AppImage
# 说明: 文件布局对齐 cargo-packager 0.11.8；升级打包器时需同步核对
function install_appimage_tools() {
  local cache_root="${XDG_CACHE_HOME:-${HOME}/.cache}/.cargo-packager/AppImage"
  local arch
  arch=$(detect_rust_arch)
  local pairs=(
    "AppRun-${arch}|https://github.com/tauri-apps/binary-releases/releases/download/apprun-old/AppRun-${arch}"
    "linuxdeploy-${arch}.AppImage|https://github.com/tauri-apps/binary-releases/releases/download/linuxdeploy/linuxdeploy-${arch}.AppImage"
    "linuxdeploy-plugin-appimage-${arch}.AppImage|https://github.com/linuxdeploy/linuxdeploy-plugin-appimage/releases/download/continuous/linuxdeploy-plugin-appimage-${arch}.AppImage"
  )

  echo ">>> Pre-seeding cargo-packager AppImage tools to ${cache_root}..."
  mkdir -p "$cache_root"

  local pair name url
  for pair in "${pairs[@]}"; do
    name=${pair%%|*}
    url=${pair#*|}
    if [[ ! -f "$cache_root/$name" ]]; then
      curl "$url" -o "$cache_root/$name"
    fi
    if [[ ! -s "$cache_root/$name" ]]; then
      echo "ERROR: AppImage 工具为空: $cache_root/$name" >&2
      exit 1
    fi
    chmod 0764 "$cache_root/$name"
  done

  echo ">>> AppImage tools ready:"
  ls -lh "$cache_root"
}

# 预置 cargo-packager 的 NSIS 插件（Linux 主机交叉打包 Windows *-setup.exe 用）
# 安装路径: ${XDG_CACHE_HOME:-$HOME/.cache}/.cargo-packager/NSIS/Plugins/x86-unicode
# 说明: 非 Windows 主机的 NSIS 分支调用系统 makensis（apt 包 nsis），并要求这两个
#       Windows 插件 DLL 存在，否则打包时现场从 GitHub 下载；文件布局对齐
#       cargo-packager 0.11.8（nsis_tauri_utils v0.2.1），升级打包器时需同步核对。
#       两个 DLL 是被嵌入安装包的 Windows 插件，makensis 只嵌入不执行
function install_nsis_tools() {
  local cache_root="${XDG_CACHE_HOME:-${HOME}/.cache}/.cargo-packager/NSIS/Plugins/x86-unicode"

  echo ">>> Pre-seeding cargo-packager NSIS plugins to ${cache_root}..."
  mkdir -p "$cache_root"

  # nsis_tauri_utils.dll 的 SHA1 与 cargo-packager 内置校验值一致，构建期先核对一次
  if [[ ! -s "$cache_root/nsis_tauri_utils.dll" ]]; then
    curl "https://github.com/tauri-apps/nsis-tauri-utils/releases/download/nsis_tauri_utils-v0.2.1/nsis_tauri_utils.dll" \
      -o "$cache_root/nsis_tauri_utils.dll"
  fi
  echo "53a7cfaeb6a4a9653d6d5fbff02a3c3b8720130a  $cache_root/nsis_tauri_utils.dll" | sha1sum -c - >/dev/null

  if [[ ! -s "$cache_root/ApplicationID.dll" ]]; then
    curl "https://github.com/tauri-apps/binary-releases/releases/download/nsis-plugins-v0/NSIS-ApplicationID.zip" \
      -o /tmp/NSIS-ApplicationID.zip
    rm -rf /tmp/nsis-applicationid
    unzip -q /tmp/NSIS-ApplicationID.zip -d /tmp/nsis-applicationid
    mv /tmp/nsis-applicationid/ReleaseUnicode/ApplicationID.dll "$cache_root/ApplicationID.dll"
    rm -rf /tmp/NSIS-ApplicationID.zip /tmp/nsis-applicationid
  fi
  if [[ ! -s "$cache_root/ApplicationID.dll" ]]; then
    echo "ERROR: NSIS 插件为空: $cache_root/ApplicationID.dll" >&2
    exit 1
  fi

  echo ">>> NSIS plugins ready:"
  ls -lh "$cache_root"
}
