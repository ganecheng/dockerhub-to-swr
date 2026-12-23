# gitea-runner-ubuntu 系列镜像

## 镜像结构

采用模块化设计，基础镜像（`gitea-runner-ubuntu`）包含通用运行时和 Docker 守护进程，各扩展镜像在此之上叠加特定场景的构建工具。

```
gitea-runner-ubuntu/                ← 基础镜像 (Dockerfile)
├── Dockerfile                      # 基础镜像
├── run.sh                          # 容器入口脚本（Docker 启动、Runner 注册、守护进程）
├── config.template.yaml            # Runner 配置文件模板（环境变量占位符）
├── modules/                        # 模块化安装脚本
│   ├── common.sh                   # 共享函数库 (curl 封装、架构检测、JDK/Maven/JMeter/Godot/Blender/Emscripten SDK/Unreal Engine/免费中文字体/Rust 安装)
│   ├── settings.xml                # Maven 阿里云镜像配置
│   ├── jdk21.sh                    # Temurin JDK 21 + Maven 3.10.3
│   ├── jdk25.sh                    # Temurin JDK 25 + Maven 3.10.3
│   ├── graalvm-jdk21.sh            # Oracle GraalVM JDK 21 + Maven 3.10.3
│   ├── graalvm-jdk25.sh            # Oracle GraalVM JDK 25 + Maven 3.10.3
│   ├── jmeter.sh                   # Temurin JDK 25 + JMeter 5.6.3
│   ├── godot.sh                    # Godot 编辑器 + Web/Windows 导出模板
│   ├── unreal.sh                   # Unreal Engine 系统依赖 + 非 root 用户 ue4 + Blender + 免费中文字体 + Emscripten SDK
│   ├── unreal-run.sh               # 以非 root 用户运行 UE 工具的包装脚本 (unreal-run)
│   └── rust.sh                     # Rust 工具链 + cargo-xwin + cargo-packager + AppImage 工具
├── Dockerfile.jdk21                # gitea-runner-ubuntu-jdk21
├── Dockerfile.jdk25                # gitea-runner-ubuntu-jdk25
├── Dockerfile.graalvm-jdk21        # gitea-runner-ubuntu-graalvm-jdk21
├── Dockerfile.graalvm-jdk25        # gitea-runner-ubuntu-graalvm-jdk25
├── Dockerfile.jmeter               # gitea-runner-ubuntu-jmeter
├── Dockerfile.flutter              # gitea-runner-ubuntu-flutter
├── Dockerfile.godot                # gitea-runner-ubuntu-godot
├── Dockerfile.unreal               # gitea-runner-ubuntu-unreal
└── Dockerfile.rust                # gitea-runner-ubuntu-rust
```

## 镜像列表

| 镜像名称                            | Dockerfile                 | 包含组件                                                                                                                                                                                                    | Runner 标签 (x86_64)                               | Runner 标签 (aarch64)                                                      |
|-------------------------------------|----------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------|----------------------------------------------------------------------------|
| `gitea-runner-ubuntu`               | `Dockerfile`               | Ubuntu 26.10 + Docker 28.5.2 + Gitea Runner 6.2.1 + Node.js 26.15.1 + Qwen Code + Python 3 + fonttools 4.69.1 + Noto Sans SC 字体 + Linux 编译工具链 (gcc/clang/cmake/ninja/GTK3) + Sculta 0.4.7 + 常用工具 | `ubuntu-latest,ubuntu-26.10`                       | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10`                               |
| `gitea-runner-ubuntu-jdk21`         | `Dockerfile.jdk21`         | + Temurin JDK 21 + Maven 3.10.3                                                                                                                                                                             | `ubuntu-latest,ubuntu-26.10,ubuntu-jdk-21`         | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10,ubuntu-aarch64-jdk-21`         |
| `gitea-runner-ubuntu-jdk25`         | `Dockerfile.jdk25`         | + Temurin JDK 25 + Maven 3.10.3                                                                                                                                                                             | `ubuntu-latest,ubuntu-26.10,ubuntu-jdk-25`         | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10,ubuntu-aarch64-jdk-25`         |
| `gitea-runner-ubuntu-graalvm-jdk21` | `Dockerfile.graalvm-jdk21` | + GraalVM JDK 21 + Maven 3.10.3 + gcc/g++/zlib1g-dev (native-image)                                                                                                                                         | `ubuntu-latest,ubuntu-26.10,ubuntu-graalvm-jdk-21` | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10,ubuntu-aarch64-graalvm-jdk-21` |
| `gitea-runner-ubuntu-graalvm-jdk25` | `Dockerfile.graalvm-jdk25` | + GraalVM JDK 25 + Maven 3.10.3 + gcc/g++/zlib1g-dev (native-image)                                                                                                                                         | `ubuntu-latest,ubuntu-26.10,ubuntu-graalvm-jdk-25` | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10,ubuntu-aarch64-graalvm-jdk-25` |
| `gitea-runner-ubuntu-jmeter`        | `Dockerfile.jmeter`        | + Temurin JDK 25 + JMeter 5.6.3                                                                                                                                                                             | `ubuntu-latest,ubuntu-26.10,ubuntu-jmeter`         | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10,ubuntu-aarch64-jmeter`         |
| `gitea-runner-ubuntu-flutter`       | `Dockerfile.flutter`       | + Flutter 3.50.4 + Android SDK (compileSdk 37.2, NDK 30, build-tools 37) + OpenJDK 21                                                                                                                       | `ubuntu-latest,ubuntu-26.10,ubuntu-flutter`        | 仅 x86_64                                                                  |
| `gitea-runner-ubuntu-godot`         | `Dockerfile.godot`         | + Godot 4.8 编辑器 + Web/Windows 导出模板                                                                                                                                                                   | `ubuntu-latest,ubuntu-26.10,ubuntu-godot`          | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10,ubuntu-aarch64-godot`          |
| `gitea-runner-ubuntu-unreal`        | `Dockerfile.unreal`        | + Unreal Engine 5.9 系统依赖 + 非 root 用户 ue4 + Blender 5.3.1 + Emscripten SDK 6.0.10（Web 打包）+ `unreal-install` / `unreal-run`（引擎本体由 job 运行时提供） + 免费中文字体 (Noto Sans/Serif SC)       | `ubuntu-latest,ubuntu-26.10,ubuntu-unreal`         | 仅 x86_64                                                                  |
| `gitea-runner-ubuntu-rust`          | `Dockerfile.rust`          | + Rust 1.100.1 (rustfmt/clippy) + cargo-xwin 0.24.2 (MSVC 交叉编译) + cargo-packager 0.11.8 + GPUI 图形依赖 (X11/Wayland/EGL/fontconfig)                                                                    | `ubuntu-latest,ubuntu-26.10,ubuntu-rust`           | `ubuntu-aarch64-latest,ubuntu-aarch64-26.10,ubuntu-aarch64-rust`           |

> 扩展镜像在基础标签之上追加各自的功能标签，无需重复声明基础标签。
> Runner 标签为 `GITEA_RUNNER_LABELS_DEFAULT` 的默认值，已按架构分列；flutter 与 unreal 扩展仅提供 x86_64 版本。
> `godot` 扩展预置 Godot 编辑器与导出模板（只保留 Web 与全部 Windows 架构，裁剪后约 683 MiB），
> 版本可用构建参数 `GODOT_VERSION` 覆盖；镜像内已提供 `godot` 命令，以及 `GODOT_BIN`、
> `GODOT_EXPORT_TEMPLATES_DIR` 两个环境变量。官方 Linux 编辑器的 `DT_NEEDED` 只依赖 libc，
> X11/Vulkan/ALSA 等均为 dlopen 加载，故 `--headless` 导入与导出无需图形、音频库；
> 非 headless 运行需另行安装 `libgl1`、`libx11-6` 等运行库。

> `unreal` 扩展面向 Unreal Engine 5.9 项目的编译构建（UBT / UAT / commandlet）与 Blender
> 资产制作。引擎本体受 EULA 与账号授权限制（GitHub 源码仓库私有、Epic 官方容器镜像
> `ghcr.io/epicgames/unreal-engine` 需组织成员凭据、Epic Games Launcher 无 Linux 版）
> **不预置在镜像中**，job 需提供 Installed Build，两种方式：
> ① 运行容器时把已解压的引擎挂载到 `UE_ROOT`（默认 `/opt/unreal-engine`），并通过
> `GITEA_RUNNER_VALID_VOLUME_n` 放行该挂载；② job 内执行 `unreal-install`，从组织内部
> 制品库下载归档后解压到 `UE_ROOT`。临时 Runner 每个 job 都是新容器，而引擎体积达数十 GB，
> 推荐方式 ①。`unreal-install` 的环境变量：`UE_INSTALLED_BUILD_URL`（必填，归档须为
> Installed Build，支持 zip / tar / tar.gz / tgz / tar.xz / tar.zst）、`UE_INSTALLED_BUILD_SHA256`
> （可选，校验归档）、`UE_INSTALLED_BUILD_TOKEN`（可选，作为 Bearer 头发送给制品库）；
> 安装后与 `UE_VERSION`（构建参数，默认 `5.9`）核对 `Engine/Build/Build.version`，
> `UE_ROOT` 已含引擎时直接跳过。镜像预装 UE 在 Linux 上的运行库（X11/GL/字体/音频/CEF）、
> Vulkan 用户态与 lavapipe 软件渲染（无 GPU 也能离屏渲染），以及从源码编译引擎所需的头文件；
> 5.9 的 clang 工具链随 Installed Build / `Setup.sh` 下发，不依赖系统编译器。
> UBT 与引擎在 Linux 上拒绝以 root 运行，镜像内置免密 sudo 用户 `ue4`，用
> `unreal-run <命令>` 以该用户身份执行（自动把 `$GITHUB_WORKSPACE` 属主改为 `ue4`，
> 其余环境变量原样保留）。Blender 默认 `5.3.1`（构建参数 `BLENDER_VERSION` 可覆盖），
> 安装在 `BLENDER_HOME`（`/opt/blender`），`BLENDER_BIN` 指向 `/usr/local/bin/blender`；
> 官方 Linux 包只有 x86_64，故本扩展仅提供 x86_64 版本。为支持 UE 5.9 的 HTML5/Web（Wasm）
> 打包，镜像预装 Emscripten SDK `6.0.10`（版本由引擎 Wasm SDK 的 `MainVersion` 钉定，可用构建参数
> `EMSCRIPTEN_VERSION` 覆盖），安装在 `WASM_EMSDK_ROOT`（默认 `/opt/emsdk`），并设置 `EMSDK`、
> 将 `/opt/emsdk` 与 `/opt/emsdk/upstream/emscripten` 加入 PATH；emsdk 目录归属 `ue4`，
> 供 `unreal-run` 下的 `emcc` 写入内嵌 cache。构建时已用与 UE 5.9 Wasm Shipping 相同的链接参数
> （wasm64 + pthread + wasmfs + emmalloc）预热 `wasm64-emscripten` 的 sysroot 系统库缓存。
> 镜像同时设置 `UE-LocalDataCachePath=/cache/UnrealDDC`：运行时把宿主机持久化目录挂载到 `/cache`
> （并保证 `ue4` 可写）即可跨临时容器复用 DDC（含 Zen 本地缓存）；未挂载时仅落在容器可写层。
>
> ```yaml
> runs-on: ubuntu-unreal
> steps:
>   - run: unreal-install
>     env:
>       UE_INSTALLED_BUILD_URL: ${{ secrets.UE_59_LINUX_URL }}
>   - run: |
>       unreal-run "$UE_ROOT/Engine/Build/BatchFiles/RunUAT.sh" BuildCookRun \
>         -project="$GITHUB_WORKSPACE/MyGame.uproject" -noP4 -platform=Linux \
>         -clientconfig=Shipping -cook -allmaps -build -stage -pak -archive \
>         -archivedirectory="$GITHUB_WORKSPACE/Build/Linux"
>   - run: blender -b --python scripts/export_assets.py
> ```

> `unreal` 扩展额外预置免费中文字体供 UE 项目界面使用：在基础镜像的 Noto Sans SC
> Regular 之上补齐 Noto Sans SC Medium/Bold 与 Noto Serif SC Regular/Bold，
> 装在系统字体目录 `/usr/local/share/fonts/opentype/noto/` 并执行 `fc-cache -f`。
> 版本分别由构建参数 `NOTO_CJK_VERSION`（默认 `Sans2.004`，与基础镜像一致）和
> `NOTO_SERIF_CJK_VERSION`（默认 `Serif2.003`）控制，job 内可直接按字体族名或
> 文件路径使用。

> `rust` 扩展预装 Rust 1.100.1（rustfmt/clippy）、cargo-xwin 0.24.2 与 cargo-packager 0.11.8，
> 并补齐 gpui-ce 在 Linux 上的 X11/Wayland/EGL/fontconfig 构建依赖；版本可分别用构建参数
> `RUST_VERSION`、`CARGO_XWIN_VERSION`、`CARGO_PACKAGER_VERSION` 覆盖。cargo-xwin 已预装
> `x86_64-pc-windows-msvc` 与 `aarch64-pc-windows-msvc` 两个目标的 std，配套 `clang-cl`
> （随基础镜像 clang）与 `lld-link`、`7z`，job 内用 `cargo xwin build --target
> x86_64-pc-windows-msvc` 即可产出 Windows .exe。MSVC CRT 与 Windows SDK 已在构建期用
> `cargo xwin cache xwin` 预取到 `XWIN_CACHE_DIR`（默认 `/opt/xwin`，x86_64 + aarch64
> 双架构），job 内交叉编译不再回源微软服务器；预取使镜像体积增大约 1 GiB，
> 升级 `CARGO_XWIN_VERSION` 后需重建以刷新缓存布局。
> 镜像同时预置 AppImage 打包工具缓存
> （`~/.cache/.cargo-packager/AppImage`）并设置 `APPIMAGE_EXTRACT_AND_RUN=1`，
> job 内首次打包不再访问 GitHub。另设置 `CARGO_NET_GIT_FETCH_WITH_CLI=true`，
> git 依赖走系统 git，便于复用代理与凭据配置。镜像不预取项目依赖，job 内首次
> `cargo build` 仍会访问 crates.io；如需加速可配置 crates.io 镜像源，或把
> `CARGO_HOME` 的 `registry` / `git` 子目录映射到持久卷。

> 基础镜像内置 Sculta（原 Forma，可用构建参数 `SCULTA_VERSION` 覆盖版本）：纯 Rust 无头
> 3D 建模引擎，面向 AI agent 提供 CLI 与 MCP server，job 内用
> `sculta eval --strict --out part.glb script.sculta` 即可生成模型并预览渲染。
> 上游 GitHub Releases 只发布 Linux musl 静态二进制（x86_64/aarch64，
> 压缩包约 1.3 MB、解压后约 2.6 MB），镜像直接安装原生二进制。

> 基础镜像预装 fonttools（`FONTTOOLS_VERSION`，默认 4.69.1）与 Noto Sans SC 源字体
> （`NOTO_CJK_VERSION`，默认 `Sans2.004`）：字体装在系统字体目录
> `/usr/local/share/fonts/opentype/noto/`。字体子集脚本会自动发现并复用，
> job 内无需再下载源字体。

## 镜像架构

基础镜像与各扩展镜像同时构建 x86_64 与 aarch64 两种架构，通过 tag 后缀区分，
aarch64 版本在 GitHub 托管的 ARM64 runner（`ubuntu-26.04-arm`）上原生构建：

| 架构    | tag 后缀   |
|---------|------------|
| x86_64  | `-x86_64`  |
| aarch64 | `-aarch64` |

Runner 默认标签（`GITEA_RUNNER_LABELS_DEFAULT`）随架构变化，避免 Gitea
调度时把任务分配到错误架构的 Runner：

- x86_64 镜像：`ubuntu-latest,ubuntu-26.10`
- aarch64 镜像：`ubuntu-aarch64-latest,ubuntu-aarch64-26.10`

扩展镜像在此基础上追加各自的功能标签（如 jdk21 的 `ubuntu-jdk-21`，
aarch64 镜像对应为 `ubuntu-aarch64-jdk-21`）。

> `flutter` 与 `unreal` 扩展仅提供 x86_64 版本：Flutter 官方未发布 linux-arm64 的 Dart SDK
> 与 Android 构建工具链二进制；Unreal Engine 不支持 Linux arm64，Blender 也未发布
> linux-arm64 官方包。

## 本地构建

```bash
# 1. 先构建基础镜像（默认 x86_64）
docker build -f gitea-runner-ubuntu/Dockerfile -t gitea-runner-ubuntu:base .

# 2. 构建扩展镜像（以 jdk21 为例）
docker build -f gitea-runner-ubuntu/Dockerfile.jdk21 --build-arg BASE_IMAGE=gitea-runner-ubuntu:base -t gitea-runner-ubuntu-jdk21:local .

# 3. 构建 aarch64 版本（在 ARM 机器上原生构建，或配合 buildx --platform linux/arm64）
docker build -f gitea-runner-ubuntu/Dockerfile --build-arg BASE_ARCH=aarch64 --build-arg ARCH_SUFFIX=-aarch64 -t gitea-runner-ubuntu:base-arm .
docker build -f gitea-runner-ubuntu/Dockerfile.jdk21 --build-arg BASE_IMAGE=gitea-runner-ubuntu:base-arm --build-arg ARCH_SUFFIX=-aarch64 -t gitea-runner-ubuntu-jdk21:local-arm .
```

## 工作原理

基础镜像已包含 Docker 守护进程和 Gitea Runner，扩展镜像在此基础上安装特定 JDK/Maven/JMeter 等工具。构建时通过
`ARG BASE_IMAGE` 引用基础镜像，无需手动处理任何依赖关系。

### 启动流程（`run.sh`）

容器启动时按顺序执行：

1. **打印启动横幅** - 显示 Runner 版本、时区、主机名、IP 及环境变量（敏感信息脱敏）
2. **导入自定义 CA 证书** - 在 Docker 守护进程启动前完成（见下文）
3. **配置国内镜像站** - APT / PIP / NPM（见下文）
4. **启动 Docker 守护进程** - 通过 `dind-hack` 配置嵌套环境，轮询等待引擎就绪
5. **加载自定义初始化脚本** - 若设置了 `INIT_SH_FILE` 则 source 执行
6. **渲染配置文件** - 从 `config.template.yaml` 模板用环境变量替换占位符
7. **注册 Runner** - 临时模式（`--ephemeral`），带超时重试（默认 30s 超时、3s 重试间隔）
8. **启动守护进程并监控** - 后台运行 `gitea-runner daemon`，主循环检测空闲超时

### 临时模式与空闲超时

Runner 以 **ephemeral 模式**运行：完成一个任务后自动退出，容器随之销毁。

容器空闲超时由 `GITEA_RUNNER_TIMEOUT_MINUTES`（默认 `120`）控制。启动时计算 deadline，任务被接收后 deadline
刷新，确保任务有充足执行时间。超时后容器自动退出。

### 配置模板（`config.template.yaml`）

基于 Gitea Runner 官方示例配置，所有可配置项通过环境变量占位符替换，支持：

- Runner 并发数、任务超时、关闭超时
- 任务容器网络/特权模式/工作目录/有效卷
- 缓存服务器（actions/cache）
- Prometheus 指标端点
- 自定义环境变量注入（支持 9 组键值对）
- Job 容器 Docker 主机地址覆盖
- GitHub Action 镜像地址替换

### 自定义初始化脚本

设置 `INIT_SH_FILE` 环境变量指向容器内脚本路径，启动时会 `source` 执行该脚本。

## 内置 Qwen Code CLI

基础镜像通过 npm 全局安装 Qwen Code CLI（可用构建参数
`QWEN_CODE_VERSION` 覆盖版本），并内置流式输出格式化脚本：仓库内 `common/fmt_stream.py`
（两个 Runner 镜像共用同一份），镜像内为 `/opt/fmt_stream.py`。

qwen 以 `--output-format stream-json` 运行时，每行输出一个 JSON 事件，直接查看可读性差。
`fmt_stream.py` 会将 JSON 流渲染为带颜色的日志（思考、回复、工具调用、执行结果）：
思考与回复正文按终端宽度折行（续行额外缩进两列，与原文换行区分；Markdown 表格行不折行，以免
复制出去不再是合法表格），工具结果按终端宽度截断。子智能体（agent/Task）的消息整体缩进一层
并带 `↳` 标记，与主智能体的输出区分；初始化行附会话号（对应 `--debug` 日志文件名）、MCP
服务器清单与目标状态变化各占一行。最终结果整篇只打印一次——与最后一条回复重复时折叠为一行
提示，回复曾被截断时只补打剩余部分。

```bash
timeout 3600 \
  qwen --debug --output-format stream-json --yolo -p "任务描述" \
  2>&1 | tee result.txt | python3 -u /opt/fmt_stream.py | tee pretty.txt
```

> 脚本仅依赖 Python 3 标准库，镜像已自带 `python3`；需通过 `python3 -u` 调用
> 以关闭输出缓冲，保证日志实时刷新。默认不输出颜色（CI/落盘场景无法渲染），
> 设置 `FORCE_COLOR` 环境变量可开启颜色；设置 `FMT_DEBUG=1` 会额外打印未识别的
> 事件类型（含截断后的事件原文）与混入的非 JSON 行，便于 qwen 升级后排查事件格式漂移。
> Windows 版镜像的等价脚本位于 `C:\opt\bin\fmt_stream.py`（见 [gitea-runner-windows](../gitea-runner-windows/README.md)）。

脚本支持的环境变量：

| 环境变量            | 默认值   | 说明                                            |
|---------------------|----------|-------------------------------------------------|
| `FORCE_COLOR`       | 关闭     | 非空且非 `0` 时输出 ANSI 颜色                   |
| `FMT_DEBUG`         | 关闭     | 非空且非 `0` 时打印未识别事件原文与非 JSON 行   |
| `FMT_TEXT_LIMIT`    | `10000`  | 单条思考/回复正文的最大字符数, `0` 表示不限制   |
| `FMT_CONTENT_LINES` | `100`    | 工具结果/最终结果最多显示的行数, `0` 表示不限制 |
| `FMT_RAW_RESULT`    | 关闭     | 非空且非 `0` 时原样输出最终结果, 不折行         |
| `FMT_WIDTH`         | 终端宽度 | 渲染宽度, 取不到终端宽度时回退 `200`            |

## 扩展新场景

添加新场景只需两步：

1. 在 `modules/` 下创建安装脚本（可复用 `common.sh` 中的函数）
2. 创建对应的 `Dockerfile.{name}`，复制脚本并设置环境变量（`JAVA_HOME`、`PATH`、`GITEA_RUNNER_LABELS_DEFAULT` 等）

## 国内镜像站配置

容器启动时自动配置国内镜像站（通过环境变量可覆盖默认值）：

| 镜像站                | 环境变量           | 默认值                                                   |
|-----------------------|--------------------|----------------------------------------------------------|
| Ubuntu APT            | `APT_MIRROR_URI`   | `https://mirrors.huaweicloud.com/ubuntu/`                |
| Python PIP            | `PIP_INDEX_URL`    | `https://mirrors.huaweicloud.com/repository/pypi/simple` |
| Python PIP (信任主机) | `PIP_TRUSTED_HOST` | `mirrors.huaweicloud.com`                                |
| NPM                   | `NPM_REGISTRY`     | `https://mirrors.huaweicloud.com/repository/npm/`        |

Maven 镜像在构建时通过 `modules/settings.xml`
固定为阿里云公共仓库（`https://maven.aliyun.com/repository/public`），不可在运行时覆盖。

> APT 和 PIP 镜像仅在首次启动时配置（检测到已存在配置文件则跳过），可安全重启。NPM 镜像每次启动均刷新。

## 自定义 CA 证书

容器启动时会自动导入自定义 CA 证书（在 Docker 守护进程启动前完成，以便 dockerd 拉取 HTTPS 镜像时即可使用）。

### 使用方法

将 PEM 格式的证书文件挂载到 `CA_CERT_DIR`（默认 `/opt/cloud/security/cert/ca`），启动时逐个导入：

- **系统侧**：拷贝到 `/usr/local/share/ca-certificates/ca-{N}.crt` 后运行 `update-ca-certificates` 刷新
  `/etc/ssl/certs/ca-certificates.crt`
- **Java 侧**：通过 `keytool` 导入到 `${JAVA_HOME}/lib/security/cacerts`（仅扩展镜像有 JAVA_HOME）

```bash
docker run -v /path/to/my-certs:/opt/cloud/security/cert/ca:ro ...
# 或自定义目录
docker run -e CA_CERT_DIR=/etc/my-certs -v /path/to/my-certs:/etc/my-certs:ro ...
```

> 证书文件应为 PEM 格式（以 `-----BEGIN CERTIFICATE-----` 开头）；所有文件按文件名排序导入，别名为 `ca-1`、`ca-2`
> ...（storepass: `changeit`）。

## 主要环境变量

| 环境变量                                   | 默认值                                                   | 说明                                                                         |
|--------------------------------------------|----------------------------------------------------------|------------------------------------------------------------------------------|
| `GITEA_INSTANCE_URL`                       | -                                                        | Gitea 实例地址（必填）                                                       |
| `GITEA_RUNNER_REGISTRATION_TOKEN`          | -                                                        | 注册令牌（与 `GITEA_RUNNER_REGISTRATION_TOKEN_FILE` 二选一，直接提供时优先） |
| `GITEA_RUNNER_REGISTRATION_TOKEN_FILE`     | -                                                        | 注册令牌文件路径（当 `GITEA_RUNNER_REGISTRATION_TOKEN` 为空时从此文件读取）  |
| `GITEA_RUNNER_NAME`                        | -                                                        | Runner 名称                                                                  |
| `GITEA_RUNNER_LABELS`                      | `GITEA_RUNNER_LABELS_DEFAULT`                            | Runner 标签（逗号分隔）                                                      |
| `GITEA_RUNNER_TIMEOUT_MINUTES`             | `120`                                                    | 容器空闲超时（分钟）                                                         |
| `GITEA_RUNNER_REGISTRATION_TIMEOUT`        | `30`                                                     | 注册超时（秒）                                                               |
| `GITEA_RUNNER_REGISTRATION_RETRY_INTERVAL` | `3`                                                      | 注册重试间隔（秒）                                                           |
| `INIT_SH_FILE`                             | -                                                        | 自定义初始化脚本路径（容器内）                                               |
| `CA_CERT_DIR`                              | `/opt/cloud/security/cert/ca`                            | 自定义 CA 证书挂载目录                                                       |
| `GITEA_RUNNER_CONFIG_TEMPLATE_FILE`        | `/opt/config.template.yaml`                              | Runner 配置模板文件路径                                                      |
| `APT_MIRROR_URI`                           | `https://mirrors.huaweicloud.com/ubuntu/`                | Ubuntu APT 镜像站                                                            |
| `PIP_INDEX_URL`                            | `https://mirrors.huaweicloud.com/repository/pypi/simple` | Python PIP 镜像站                                                            |
| `PIP_TRUSTED_HOST`                         | `mirrors.huaweicloud.com`                                | PIP 信任主机                                                                 |
| `NPM_REGISTRY`                             | `https://mirrors.huaweicloud.com/repository/npm/`        | NPM 镜像站                                                                   |
