# 依赖的开源组件版本号

> 本文件统计本仓库中所有 Dockerfile、GitHub Actions workflow 和 shell 脚本引用的开源组件版本号。
>
> 最后更新：2026-12-05

---

## 1. 基础镜像

| 组件                           | 版本                             | MAJOR 最新版本                   | MINOR 最新版本                   | PATCH 最新版本                   | 查询地址                                                                     | 引用文件                                                                                                                                                                                                                | 说明                                                                           |
|--------------------------------|----------------------------------|-----------------------|-----------------------|-----------------------|------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------------|
| Ubuntu (stonking)              | `stonking-20261117.1`            | `stonking-20261117.1` (已是最新) | `stonking-20261117.1` (已是最新) | `stonking-20261117.1` (已是最新) | https://github.com/docker-library/official-images/blob/master/library/ubuntu | `ubuntu/Dockerfile`                                                                                                                                                                                                     | Ubuntu 26.10 基础镜像                                                          |
| pytorch/pytorch                | `2.15.0-cuda13.4-cudnn9-runtime` | `2.15.0` (已是最新)              | `2.15.0` (已是最新)              | `2.15.0` (已是最新)              | https://github.com/pytorch/pytorch/releases                                  | `pytorch/Dockerfile`                                                                                                                                                                                                    | PyTorch 官方运行时基础镜像 (Ubuntu 24.04 + Python 3.12 + torch/CUDA 13.4 预装) |
| Windows Server Core (ltsc2025) | `ltsc2025`                       | `ltsc2025` (已是最新)            | `ltsc2025` (已是最新)            | `ltsc2025` (已是最新)            | https://hub.docker.com/r/amitie10g/visualstudio2022-workload-vctools/tags    | `windows/Dockerfile` (via `amitie10g/visualstudio2022-workload-vctools`)                                                                                                                                                | Windows 构建基础镜像                                                           |
| 自建 Ubuntu 镜像               | `20261127_150040`                | -                                | -                                | -                                | https://github.com/users/ganecheng/packages/container/package/ubuntu         | `k3s/Dockerfile`, `dumbproxy/Dockerfile`, `mirrorproxy/Dockerfile`, `download_file/Dockerfile`, `gitea-runner-ubuntu/Dockerfile`, `ttyd/Dockerfile`, `audio-cpp/Dockerfile`, `unbound/Dockerfile`                       | 基于 `ubuntu/Dockerfile` 构建的内部镜像 (x86_64 / aarch64 双架构)              |
| 自建 Windows 镜像              | `20261127_150052`                | -                                | -                                | -                                | https://github.com/users/ganecheng/packages/container/package/windows        | `gitea-runner-windows/Dockerfile` (`Dockerfile.flutter` / `Dockerfile.godot` / `Dockerfile.rust` / `Dockerfile.unreal` 经 `BASE_IMAGE` 继承)                                                                            | 基于 `windows/Dockerfile` 构建的内部镜像                                       |
| 自建 PyTorch 镜像              | `20261127_150105`                | -                                | -                                | -                                | https://github.com/users/ganecheng/packages/container/package/pytorch        | `comfyui/Dockerfile`                                                                                                                                                                                                    | 基于 `pytorch/Dockerfile` 构建的内部镜像                                       |

---

## 2. 容器运行时 & 基础设施

| 组件             | 版本            | MAJOR 最新版本     | MINOR 最新版本             | PATCH 最新版本             | 查询地址                                                | 引用文件                                                                                                               | 说明                                                            |
|------------------|-----------------|--------------------|----------------------------|----------------------------|---------------------------------------------------------|------------------------------------------------------------------------------------------------------------------------|-----------------------------------------------------------------|
| Docker CE        | `28.5.2`        | `29.10.1`          | `28.5.2` (已是最新)        | `28.5.2` (已是最新)        | https://download.docker.com/linux/static/stable/x86_64/ | `gitea-runner-ubuntu/Dockerfile` (静态二进制), 各 workflow (`docker/setup-docker-action@v5` with `version: 'v28.5.2'`) | 容器引擎 (28.x 已被 29.x 取代)                                  |
| Docker CE (apt)  | apt 默认最新    | -                  | -                          | -                          | https://download.docker.com/linux/ubuntu/               | `k3s/Dockerfile`                                                                                                       | 通过 Docker 官方 APT 源安装                                     |
| containerd.io    | apt 默认最新    | -                  | -                          | -                          | https://download.docker.com/linux/ubuntu/               | `k3s/Dockerfile`                                                                                                       | Docker CE 运行依赖                                              |
| k3s              | `v1.34.13+k3s1` | `v1.37.3+k3s1`     | `v1.34.13+k3s1` (已是最新) | `v1.34.13+k3s1` (已是最新) | https://update.k3s.io/v1-release/channels               | `k3s/Dockerfile`                                                                                                       | 轻量级 Kubernetes 发行版                                        |
| tini             | apt 默认最新    | -                  | -                          | -                          | -                                                       | `ubuntu/Dockerfile`                                                                                                    | PID 1 进程管理                                                  |
| skopeo           | apt 默认最新    | -                  | -                          | -                          | -                                                       | `ubuntu/Dockerfile`                                                                                                    | 镜像同步工具                                                    |
| yq               | apt 默认最新    | -                  | -                          | -                          | -                                                       | `ubuntu/Dockerfile`                                                                                                    | YAML 处理工具                                                   |
| Linux 编译工具链 | apt 默认最新    | -                  | -                          | -                          | -                                                       | `gitea-runner-ubuntu/Dockerfile`                                                                                       | build-essential/clang/cmake/ninja-build/pkg-config/libgtk-3-dev |
| dumbproxy        | `1.52.3`        | `1.52.3` (已是最新) | `1.52.3` (已是最新) | `1.52.3` (已是最新) | https://github.com/SenseUnit/dumbproxy/releases         | `dumbproxy/Dockerfile`                                                                                                 | 轻量 HTTP 代理                                                  |
| MirrorProxy      | `1.7.2-ext10`   | `1.8.3`            | `1.7.3`                    | `1.7.3`                    | https://github.com/inbjo/MirrorProxy/releases           | `mirrorproxy/Dockerfile`                                                                                               | 自部署镜像代理平台 (自建修复版，基于上游 1.7.2)                 |
| ttyd             | `1.7.7`         | `1.7.7` (已是最新) | `1.7.7` (已是最新)         | `1.7.7` (已是最新)         | https://github.com/tsl0922/ttyd/releases                | `ttyd/Dockerfile`                                                                                                      | Web 终端共享工具                                                |
| audio.cpp        | `v0.9.7`        | `v0.9.7` (已是最新) | `v0.9.7` (已是最新)      | `v0.9.7` (已是最新)      | https://github.com/0xShug0/audio.cpp/releases           | `audio-cpp/Dockerfile`                                                                                                 | 语音 AI 推理服务 (Vulkan 预编译二进制)                          |
| unbound          | apt 默认最新    | -                  | -                          | -                          | -                                                       | `unbound/Dockerfile`                                                                                                   | 验证性递归缓存 DNS 解析器                                       |
| dind 辅助脚本    | `master`        | -                  | -                          | -                          | https://github.com/moby/moby/tree/master/hack           | `k3s/Dockerfile`, `gitea-runner-ubuntu/Dockerfile`                                                                     | 来自 `moby/moby` 的嵌套 Docker 配置                             |

---

## 3. Gitea Runner & CI/CD 工具

| 组件                       | 版本                              | MAJOR 最新版本               | MINOR 最新版本               | PATCH 最新版本               | 查询地址                                                                           | 引用文件                                                                                                                                                             | 说明                                                                       |
|----------------------------|-----------------------------------|------------------------------|------------------------------|------------------------------|------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------|
| Gitea Runner               | `6.1.0`                           | `6.1.0` (已是最新)           | `6.1.0` (已是最新)           | `6.1.0` (已是最新)           | https://gitea.com/gitea/runner/releases                                            | `gitea-runner-ubuntu/Dockerfile`, `gitea-runner-windows/Dockerfile`                                                                                                  | CI/CD Runner                                                               |
| Node.js                    | `26.14.0`                         | `26.14.0` (已是最新)      | `26.14.0` (已是最新)      | `26.14.0` (已是最新)      | https://nodejs.org/dist/index.json                                                 | `gitea-runner-ubuntu/Dockerfile`, `gitea-runner-windows/Dockerfile`                                                                                                  | JavaScript 运行时                                                          |
| Qwen Code                  | `0.29.3`                          | `0.29.3` (已是最新)      | `0.29.3` (已是最新)      | `0.29.3` (已是最新)      | https://registry.npmjs.org/@qwen-code/qwen-code                                    | `gitea-runner-ubuntu/Dockerfile`, `gitea-runner-windows/Dockerfile`                                                                                                  | 终端 AI 编码助手                                                           |
| kubectl                    | `1.37.3`                          | `1.37.3` (已是最新)          | `1.37.3` (已是最新)          | `1.37.3` (已是最新)          | https://dl.k8s.io/release/stable.txt                                               | `gitea-runner-ubuntu/Dockerfile`                                                                                                                                     | Kubernetes 命令行工具                                                      |
| Helm                       | `4.3.2`                           | `4.3.2` (已是最新)           | `4.3.2` (已是最新)           | `4.3.2` (已是最新)           | https://github.com/helm/helm/releases                                              | `gitea-runner-ubuntu/Dockerfile`, `k3s/Dockerfile`                                                                                                                   | Kubernetes 包管理器                                                        |
| GitHub CLI                 | `2.106.0`                         | `2.106.0` (已是最新)         | `2.106.0` (已是最新)         | `2.106.0` (已是最新)         | https://github.com/cli/cli/releases                                                | `gitea-runner-ubuntu/Dockerfile`, `gitea-runner-windows/Dockerfile`                                                                                                  | GitHub 命令行工具                                                          |
| Gitea CLI                  | `0.16.0`                          | `0.16.0` (已是最新)          | `0.16.0` (已是最新)          | `0.16.0` (已是最新)          | https://gitea.com/gitea/tea/releases                                               | `gitea-runner-ubuntu/Dockerfile`, `gitea-runner-windows/Dockerfile`                                                                                                  | Gitea 命令行工具                                                           |

---

## 4. Rust 工具链 & 打包工具

| 组件                       | 版本                              | MAJOR 最新版本               | MINOR 最新版本               | PATCH 最新版本               | 查询地址                                                                           | 引用文件                                                                                                                                                             | 说明                                                                       |
|----------------------------|-----------------------------------|------------------------------|------------------------------|------------------------------|------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------------|----------------------------------------------------------------------------|
| Rust                       | `1.100.1`                         | `1.100.1` (已是最新)         | `1.100.1` (已是最新)         | `1.100.1` (已是最新)         | https://static.rust-lang.org/dist/                                                 | `gitea-runner-ubuntu/Dockerfile.rust`, `gitea-runner-windows/Dockerfile.rust`, `gitea-runner-ubuntu/modules/rust.sh`, `gitea-runner-windows/modules/rust.sh`         | Rust 工具链                                                                |
| cargo-packager             | `0.11.8`                          | `0.11.8` (已是最新)          | `0.11.8` (已是最新)          | `0.11.8` (已是最新)          | https://crates.io/crates/cargo-packager                                            | `gitea-runner-ubuntu/Dockerfile.rust`, `gitea-runner-windows/Dockerfile.rust`, `gitea-runner-ubuntu/modules/rust.sh`, `gitea-runner-windows/modules/rust.sh`         | Windows/Linux 打包工具                                                     |
| cargo-xwin                 | `0.24.2`                          | `0.24.2` (已是最新)          | `0.24.2` (已是最新)          | `0.24.2` (已是最新)          | https://crates.io/crates/cargo-xwin                                                | `gitea-runner-ubuntu/Dockerfile.rust`, `gitea-runner-ubuntu/modules/rust.sh`, `gitea-runner-ubuntu/modules/common.sh`                                                 | MSVC 目标交叉编译工具（构建 Windows .exe，CRT/SDK 预取，lld/7z 由 apt 提供） |
| NSIS                       | `3.9`                             | -                            | -                            | -                            | https://crates.io/crates/cargo-packager                                            | `gitea-runner-windows/modules/common.sh`                                                                                                                             | Windows 安装包制作工具（被动跟随 cargo-packager 钉定版本，禁止单独升级）   |
| ApplicationID 插件         | `nsis-plugins-v0`                 | -                            | -                            | -                            | https://github.com/tauri-apps/binary-releases/releases/tag/nsis-plugins-v0         | `gitea-runner-windows/modules/common.sh`                                                                                                                             | NSIS 应用 ID 插件                                                          |
| nsis_tauri_utils           | `0.2.1`                           | -                            | -                            | -                            | https://crates.io/crates/cargo-packager                                            | `gitea-runner-windows/modules/common.sh`                                                                                                                             | NSIS Tauri 工具插件（被动跟随 cargo-packager 钉定版本，禁止单独升级）      |
| AppImage 打包工具          | `continuous / apprun-old`         | -                            | -                            | -                            | https://github.com/linuxdeploy/linuxdeploy-plugin-appimage/releases                | `gitea-runner-ubuntu/modules/common.sh`                                                                                                                              | AppRun/linuxdeploy 工具缓存                                                |

---

## 5. Java 开发环境

| 组件                 | 版本      | MAJOR 最新版本     | MINOR 最新版本     | PATCH 最新版本     | 查询地址                                       | 引用文件                                                                                                                   | 说明                   |
|----------------------|-----------|--------------------|--------------------|--------------------|------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------|------------------------|
| OpenJDK 21 (Temurin) | latest GA | -                  | -                  | -                  | https://api.adoptium.net/v3/info/release_names | `gitea-runner-ubuntu/modules/jdk21.sh`, `gitea-runner-ubuntu/modules/flutter.sh`, `gitea-runner-ubuntu/Dockerfile.flutter` | Eclipse Temurin JDK 21 |
| OpenJDK 25 (Temurin) | latest GA | -                  | -                  | -                  | https://api.adoptium.net/v3/info/release_names | `gitea-runner-ubuntu/modules/jdk25.sh`, `gitea-runner-ubuntu/modules/jmeter.sh`                                            | Eclipse Temurin JDK 25 |
| GraalVM JDK 21       | latest    | -                  | -                  | -                  | https://www.graalvm.org/downloads/             | `gitea-runner-ubuntu/modules/graalvm-jdk21.sh`                                                                             | Oracle GraalVM JDK 21  |
| GraalVM JDK 25       | latest    | -                  | -                  | -                  | https://www.graalvm.org/downloads/             | `gitea-runner-ubuntu/modules/graalvm-jdk25.sh`                                                                             | Oracle GraalVM JDK 25  |
| Apache Maven         | `3.10.2`  | `3.10.2` (已是最新) | `3.10.2` (已是最新) | `3.10.2` (已是最新) | https://github.com/apache/maven/releases       | `gitea-runner-ubuntu/modules/graalvm-jdk21.sh`, `graalvm-jdk25.sh`, `jdk21.sh`, `jdk25.sh` (`common.sh` 提供函数)          | 项目构建工具           |
| Apache JMeter        | `5.6.3`   | `5.6.3` (已是最新) | `5.6.3` (已是最新) | `5.6.3` (已是最新) | https://github.com/apache/jmeter/releases      | `gitea-runner-ubuntu/modules/jmeter.sh` (`common.sh` 提供函数)                                                             | 性能测试工具           |

---

## 6. Flutter & Android SDK

| 组件                       | 版本                   | MAJOR 最新版本             | MINOR 最新版本             | PATCH 最新版本             | 查询地址                                                                          | 引用文件                                                                                                                       | 说明                                            |
|----------------------------|------------------------|----------------------------|----------------------------|----------------------------|-----------------------------------------------------------------------------------|--------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------|
| Flutter SDK                | `3.50.1`               | `3.50.1` (已是最新) | `3.50.1` (已是最新) | `3.50.1` (已是最新) | https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json | `gitea-runner-ubuntu/Dockerfile.flutter`, `gitea-runner-windows/Dockerfile.flutter`, `gitea-runner-windows/modules/flutter.sh` | Flutter 跨平台框架                              |
| Android Command-line Tools | `17093898`             | `17093898`                 | `17093898`                 | `17093898`                 | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android SDK 命令行工具 (cmdline-tools 24.0)     |
| Android Platform Tools     | latest                 | -                          | -                          | -                          | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | ADB 等平台工具                                  |
| Android SDK Platform 37    | API 37.0 / 37.1 / 37.2 | API 37.2 (已是最新)        | API 37.2 (已是最新)        | API 37.2 (已是最新)        | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android 37 编译平台 (37.0 / 37.1 / 37.2 各一份) |
| Android SDK Platform 36    | API 36 / 36.1          | API 37.2                   | API 36.1 (已是最新)        | API 36.1 (已是最新)        | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android 36 编译平台 (36 与 36.1 各一份)         |
| Android SDK Platform 35    | API 35                 | API 37.2                   | API 35 (已是最新)          | API 35 (已是最新)          | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android 35 编译平台                             |
| Android Build Tools 37     | `37.0.0`               | `37.0.0` (已是最新)        | `37.0.0` (已是最新)        | `37.0.0` (已是最新)        | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android 构建工具                                |
| Android Build Tools 36     | `36.0.0` / `36.1.0`    | `37.0.0`                   | `36.1.0` (已是最新)        | `36.1.0` (已是最新)        | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android 构建工具                                |
| Android Build Tools 35     | `35.0.0` / `35.0.1`    | `37.0.0`                   | `35.0.1` (已是最新)        | `35.0.1` (已是最新)        | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android 构建工具                                |
| Android NDK 30             | `30.0.16248370`        | `30.0.16248370` (已是最新) | `30.0.16248370` (已是最新) | `30.0.16248370` (已是最新) | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android NDK r30                                 |
| Android NDK 28             | `28.2.13676358`        | `30.0.16248370` (r30)      | `28.2.13676358` (已是最新) | `28.2.13676358` (已是最新) | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android NDK r28                                 |
| Android CMake              | `3.22.1`               | `4.1.2`                    | `3.31.6`                   | `3.22.1` (已是最新)        | https://dl.google.com/android/repository/repository2-3.xml                        | `gitea-runner-ubuntu/Dockerfile.flutter`                                                                                       | Android NDK 内置 CMake                          |

---

## 7. 游戏引擎 (Godot & Unreal)

| 组件                       | 版本              | MAJOR 最新版本         | MINOR 最新版本         | PATCH 最新版本         | 查询地址                                                                                    | 引用文件                                                                                                                                                                                                      | 说明                                                                                              |
|--------------------------|-----------------|---------------------|---------------------|---------------------|-------------------------------------------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------------------------------------|-------------------------------------------------------------------------|
| Godot Engine               | `4.7.2`           | `4.7.2` (已是最新)     | `4.7.2` (已是最新)     | `4.7.2` (已是最新)     | https://github.com/godotengine/godot/releases                                               | `gitea-runner-ubuntu/Dockerfile.godot`, `gitea-runner-ubuntu/modules/godot.sh`, `gitea-runner-windows/Dockerfile.godot`, `gitea-runner-windows/modules/godot.sh`                                              | 游戏引擎 (headless 导入/导出，Ubuntu 与 Windows 双端)                                             |
| Godot 导出模板             | `4.7.2`           | `4.7.2` (已是最新)     | `4.7.2` (已是最新)     | `4.7.2` (已是最新)     | https://github.com/godotengine/godot/releases                                               | `gitea-runner-ubuntu/modules/godot.sh`, `gitea-runner-windows/modules/godot.sh`                                                                                                                               | 仅保留 Web 与 Windows 平台 (裁剪后约 683 MiB)                                                     |
| Unreal Engine              | `5.8`（目标版本） | `5.8.4` (已是最新)     | `5.8.4` (已是最新)     | `5.8.4` (已是最新)     | https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-engine-5-8-release-notes | `gitea-runner-ubuntu/Dockerfile.unreal`, `gitea-runner-ubuntu/modules/unreal.sh`, `gitea-runner-windows/Dockerfile.unreal`, `gitea-runner-windows/modules/unreal.sh`                                          | 虚幻引擎 5.8 游戏开发目标版本（工具链型扩展，镜像不含引擎本体，Ubuntu 与 Windows 双端，详见备注） |
| .NET SDK (UnrealBuildTool) | `10.0.404`        | `10.0.404` (已是最新)  | `10.0.404` (已是最新)  | `10.0.404` (已是最新)  | https://builds.dotnet.microsoft.com/dotnet/release-metadata/10.0/releases.json              | `gitea-runner-ubuntu/Dockerfile.unreal`, `gitea-runner-ubuntu/modules/unreal.sh`, `gitea-runner-windows/Dockerfile.unreal`, `gitea-runner-windows/modules/unreal.sh`, `gitea-runner-ubuntu/modules/common.sh` | UnrealBuildTool 宿主运行时 (构建参数 `DOTNET_VERSION` 可覆盖，Ubuntu 与 Windows 双端)             |
| DirectX Runtime (Jun 2010) | `Jun 2010`        | -                      | -                      | -                      | https://www.microsoft.com/en-us/download/details.aspx?id=8109                               | `gitea-runner-windows/modules/unreal.sh` (`common.sh` 提供函数)                                                                                                                                               | UE 运行所需系统 DLL (XInput 1.3/D3DCompiler 43/X3DAudio 1.7/XAudio 2.7 等，跟随 ue4-docker 清单)  |
| DirectX Shader Compiler    | `1.10.2611`       | `1.10.2611` (已是最新) | `1.10.2611` (已是最新) | `1.10.2611` (已是最新) | https://github.com/microsoft/DirectXShaderCompiler/releases                                 | `gitea-runner-windows/modules/unreal.sh`                                                                                                                                                                      | dxcompiler.dll/dxil.dll 写入 System32 (dxcompiler 2026-11-26 快照)                                |
| Vulkan Runtime             | `1.4.304.0`       | `1.4.363.1`            | `1.4.363.1`            | `1.4.363.1`            | https://sdk.lunarg.com/sdk/versions.json                                                    | `gitea-runner-windows/modules/unreal.sh`                                                                                                                                                                      | vulkan-1.dll 写入 System32 (Components 包仅 1.4.304.0 提供，详见备注)                             |

---

## 8. Windows 构建工具

| 组件                    | 版本                  | MAJOR 最新版本        | MINOR 最新版本        | PATCH 最新版本        | 查询地址                                                               | 引用文件                                                       | 说明                                        |
|-------------------------|-----------------------|-----------------------|-----------------------|-----------------------|------------------------------------------------------------------------|----------------------------------------------------------------|---------------------------------------------|
| Git (Chocolatey)        | latest                | -                     | -                     | -                     | https://community.chocolatey.org/packages/git                          | `windows/Dockerfile`                                           | 通过 Chocolatey 安装                        |
| PowerShell (Chocolatey) | latest                | -                     | -                     | -                     | https://community.chocolatey.org/packages/powershell-core              | `windows/Dockerfile`                                           | 通过 Chocolatey 安装 `powershell-core`      |
| NuGet                   | latest                | -                     | -                     | -                     | https://community.chocolatey.org/packages/nuget.commandline            | `windows/Dockerfile`                                           | .NET 包管理器                               |
| Chocolatey              | latest                | -                     | -                     | -                     | https://community.chocolatey.org/packages/chocolatey                   | `windows/Dockerfile`                                           | Windows 包管理器                            |
| Python 3 (Chocolatey)   | latest                | -                     | -                     | -                     | https://community.chocolatey.org/packages/python3                      | `gitea-runner-windows/Dockerfile`                              | 供 fmt_stream.py 使用                       |
| VS Build Tools 2022     | 17 release            | 17 release (已是最新) | 17 release (已是最新) | 17 release (已是最新) | https://learn.microsoft.com/visualstudio/releases/2022/release-history | `windows/Dockerfile`                                           | Visual Studio Build Tools                   |
| ATL (VS 2022 组件)      | latest                | -                     | -                     | -                     | https://learn.microsoft.com/visualstudio/releases/2022/release-history | `windows/Dockerfile`                                           | 原生插件编译依赖 (atlbase.h)                |
| MSVC v143               | latest (VS 2022)      | -                     | -                     | -                     | https://learn.microsoft.com/visualstudio/releases/2022/release-history | `windows/Dockerfile`                                           | C/C++ 编译器工具链                          |
| Windows SDK             | latest (VS 2022 安装) | -                     | -                     | -                     | https://learn.microsoft.com/visualstudio/releases/2022/release-history | `windows/Dockerfile`                                           | 通过 VS Build Tools 安装                    |
| CMake                   | latest (VS 内置)      | -                     | -                     | -                     | https://learn.microsoft.com/visualstudio/releases/2022/release-history | `windows/Dockerfile`, `gitea-runner-windows/Dockerfile.rust`   | C/C++ 构建系统                              |
| Ninja (Chocolatey)      | latest                | -                     | -                     | -                     | https://community.chocolatey.org/packages/ninja                        | `gitea-runner-windows/modules/common.sh`                       | CMAKE_GENERATOR=Ninja 依赖                  |
| Mozilla CA 证书包       | latest                | -                     | -                     | -                     | https://curl.se/docs/caextract.html                                    | `gitea-runner-windows/modules/common.sh`                       | 供 Dart/Flutter TLS 验证使用 (`cacert.pem`) |
| 7-Zip (Chocolatey)      | latest                | -                     | -                     | -                     | https://community.chocolatey.org/packages/7zip                         | `gitea-runner-windows/modules/godot.sh` (`common.sh` 提供函数) | Godot 编辑器与导出模板解压依赖              |

---

## 9. Python & AI 框架

| 组件            | 版本                    | MAJOR 最新版本      | MINOR 最新版本      | PATCH 最新版本      | 查询地址                                  | 引用文件                                     | 说明                                |
|-----------------|-------------------------|---------------------|---------------------|---------------------|-------------------------------------------|----------------------------------------------|-------------------------------------|
| Python 3        | apt 默认最新            | -                   | -                   | -                   | -                                         | `ubuntu/Dockerfile`, `pytorch/os_init.sh`    | Python 运行时                       |
| PyTorch         | `2.15.0` (基础镜像内置) | `2.15.0` (已是最新) | `2.15.0` (已是最新) | `2.15.0` (已是最新) | https://pypi.org/project/torch/           | `pytorch/Dockerfile`                         | 深度学习框架 (pytorch 官方镜像预装) |
| torchvision     | `0.29.*` (基础镜像内置) | `0.29.2` (已是最新) | `0.29.2` (已是最新) | `0.29.2` (已是最新) | https://pypi.org/project/torchvision/     | `pytorch/Dockerfile`                         | 计算机视觉库 (pytorch 官方镜像预装) |
| torchcodec      | `0.17.*`                | `1.0.0`             | `0.17.0` (已是最新) | `0.17.0` (已是最新) | https://pypi.org/project/torchcodec/      | `pytorch/install_pytorch.sh`                 | 视频编解码库 (cu132 wheel)          |
| torchaudio      | `2.11.*` (基础镜像内置) | `2.11.1` (已是最新) | `2.11.1` (已是最新) | `2.11.1` (已是最新) | https://pypi.org/project/torchaudio/      | `pytorch/Dockerfile`                         | 音频处理库 (pytorch 官方镜像预装)   |
| uv              | latest (`-U`)           | -                   | -                   | -                   | https://pypi.org/project/uv/              | `pytorch/os_init.sh`                         | Python 包管理器                     |
| huggingface-hub | latest (`[cli,hf_xet]`) | -                   | -                   | -                   | https://pypi.org/project/huggingface-hub/ | `pytorch/os_init.sh`                         | HuggingFace 模型下载工具            |
| modelscope      | latest                  | -                   | -                   | -                   | https://pypi.org/project/modelscope/      | `pytorch/os_init.sh`                         | ModelScope 模型下载工具             |
| ffmpeg          | apt 默认最新            | -                   | -                   | -                   | -                                         | `pytorch/os_init.sh`, `audio-cpp/Dockerfile` | 音视频处理工具                      |

---

## 10. AI 模型项目 (Git Commit 锁定)

> ComfyUI 版本取数说明：以 GitHub Releases 中实际存在的版本为准，不能以
> Git tags 为准（仓库可能存在尚未发布 Release 的 tag）。

| 项目    | 仓库                | Commit    | MAJOR 最新版本 | MINOR 最新版本       | PATCH 最新版本       | 查询地址                                      | 引用文件          | 说明              |
|---------|---------------------|-----------|----------------|----------------------|----------------------|-----------------------------------------------|-------------------|-------------------|
| ComfyUI | `Comfy-Org/ComfyUI` | `v0.47.0` | `v0.47.0` (已是最新) | `v0.47.0` (已是最新) | `v0.47.0` (已是最新) | https://github.com/Comfy-Org/ComfyUI/releases | `comfyui/code.sh` | AI 图像生成工作流 |

---

## 11. GitHub Actions

| Action                       | 版本 | MAJOR 最新版本      | MINOR 最新版本      | PATCH 最新版本      | 查询地址                                               | 引用文件                    | 说明              |
|------------------------------|------|---------------------|---------------------|---------------------|--------------------------------------------------------|-----------------------------|-------------------|
| `actions/checkout`           | `v7` | `v7.0.1` (已是最新) | `v7.0.1` (已是最新) | `v7.0.1` (已是最新) | https://github.com/actions/checkout/releases           | 全部 workflow               | 代码检出          |
| `docker/setup-docker-action` | `v5` | `v5.7.0` (已是最新) | `v5.7.0` (已是最新) | `v5.7.0` (已是最新) | https://github.com/docker/setup-docker-action/releases | 全部 workflow               | Docker 环境初始化 |
| `docker/login-action`        | `v4` | `v4.8.0` (已是最新) | `v4.8.0` (已是最新) | `v4.8.0` (已是最新) | https://github.com/docker/login-action/releases        | 全部需登录 ghcr 的 workflow | 容器仓库登录      |
| `actions/upload-artifact`    | `v7` | `v7.0.2` (已是最新) | `v7.0.2` (已是最新) | `v7.0.2` (已是最新) | https://github.com/actions/upload-artifact/releases    | `issue-sync-image.yml`      | 构建产物上传      |

---

## 12. Ubuntu 系统包

以下包通过 `apt-get install` 安装在 `ubuntu/Dockerfile` 中，使用 apt 默认最新版本：

`ca-certificates` `curl` `dos2unix` `iptables` `tini` `git` `tzdata` `locales` `libfreetype6` `net-tools` `findutils`
`util-linux` `binutils` `zip` `unzip` `bc` `file` `fontconfig` `sudo` `jq` `openssl` `iproute2` `iputils-ping` `telnet`
`bind9-dnsutils` `wget` `zstd` `xz-utils` `bzip2` `gzip` `pigz` `vim` `tree` `python3` `python3-pip` `python3-venv`
`git-lfs` `skopeo` `aria2` `yq` `rsync` `debmirror`

### 下游镜像追加的系统包

| 镜像 / 脚本                             | 追加包                                                                     | 说明                                    |
|---------------------------------------|--------------------------------------------------------------------------|---------------------------------------|
| `k3s/Dockerfile`                        | `kmod` `procps`                                                            | k3s 运行所需工具                        |
| `audio-cpp/Dockerfile`                  | `libgomp1` `ffmpeg` `libvulkan1` `mesa-vulkan-drivers`                     | OpenMP / 音频 I/O / Vulkan 加载器与驱动 |
| `unbound/Dockerfile`                    | `unbound` `unbound-anchor`                                                 | 递归缓存 DNS 解析器及根信任锚           |
| `gitea-runner-ubuntu/modules/common.sh` | `gcc` `g++` `zlib1g-dev` (仅 GraalVM 模块)                                 | GraalVM `native-image` 编译依赖         |
| `pytorch/os_init.sh`                    | `vim` `git` `git-lfs` `net-tools` `tree` `curl` `wget` `ffmpeg`            | PyTorch 镜像常用工具                    |
| `download_file.yml`                     | `aria2`                                                                    | 多线程下载工具                          |
| `gitea-runner-ubuntu/modules/unreal.sh` | `libicu-dev` `libx11-6` `libgl1` `libegl1` `libasound2` `xdg-user-dirs` 等 | UE headless 运行库 + .NET ICU 依赖      |

---

## 13. 镜像构建依赖与触发顺序 (Phase)

> 下游 Dockerfile 通过 timestamp tag 硬编码引用上游镜像
> （如 `20261127_150040`）。
> Phase 1 构建成功后会自动创建 PR 更新下游 Dockerfile 的 FROM tag（分支 `auto/update-*-base`）。
> 两个 Phase 的 GitHub `schedule` 已移除（定时队列拥堵导致触发不准时），
> 改由 gsc-config 仓库的 Gitea 工作流
> `trigger-github-repo-image-build.yml` 调 GitHub API 触发，时间不变：
> Phase 1 周五 15:00、Phase 2 周六 03:00 北京时间。合并 PR 后也可手动触发
> Phase 2，或在 Gitea 上手动触发该工作流。

### Phase 1 — 基础镜像（无依赖，可并行触发）

| Workflow      | 镜像                                 | FROM                            | 定时触发              | 自动 PR 分支               |
|---------------|--------------------------------------|---------------------------------|-----------------------|----------------------------|
| `ubuntu.yml`  | `gsc-hub/ubuntu:<ts>-x86_64/aarch64` | 官方 Ubuntu 26.10               | Gitea 触发 周五 15:00 | `auto/update-ubuntu-base`  |
| `windows.yml` | `gsc-hub/windows:<ts>-x86_64`        | Windows Server Core (ltsc2025)  | Gitea 触发 周五 15:00 | `auto/update-windows-base` |
| `pytorch.yml` | `gsc-hub/pytorch:<ts>-x86_64`        | pytorch/pytorch 2.15.0-cuda13.4 | Gitea 触发 周五 15:00 | `auto/update-pytorch-base` |

### Phase 2 - 依赖 Phase 1（合并 Phase 1 自动创建的 PR 后触发）

| Workflow                   | 镜像                                                                                                                               | 依赖 (Phase 1) | 定时触发              | 引用文件                          |
|--------------------------|-------------------------------------------------------------------------------------------------------------------------|--------------|---------------------|---------------------------------|
| `gitea-runner-ubuntu.yml`  | `gitea-runner-ubuntu` + 9 扩展 (jdk21 / jdk25 / graalvm-jdk21 / graalvm-jdk25 / jmeter / flutter / godot / rust / unreal)          | ubuntu 双架构  | Gitea 触发 周六 03:00 | `gitea-runner-ubuntu/Dockerfile`  |
| `gitea-runner-windows.yml` | `gitea-runner-windows` + flutter / godot / rust / unreal 扩展                                                                      | windows        | Gitea 触发 周六 03:00 | `gitea-runner-windows/Dockerfile` |
| `k3s.yml`                  | `gsc-hub/k3s:<ts>-x86_64`                                                                                                          | ubuntu         | Gitea 触发 周六 03:00 | `k3s/Dockerfile`                  |
| `dumbproxy.yml`            | `gsc-hub/dumbproxy:<ts>-x86_64`                                                                                                    | ubuntu         | Gitea 触发 周六 03:00 | `dumbproxy/Dockerfile`            |
| `mirrorproxy.yml`          | `gsc-hub/mirrorproxy:<ts>-x86_64`                                                                                                  | ubuntu         | Gitea 触发 周六 03:00 | `mirrorproxy/Dockerfile`          |
| `ttyd.yml`                 | `gsc-hub/ttyd:<ts>-x86_64`                                                                                                         | ubuntu         | Gitea 触发 周六 03:00 | `ttyd/Dockerfile`                 |
| `audio-cpp.yml`            | `gsc-hub/audio-cpp:<ts>-x86_64`                                                                                                    | ubuntu         | Gitea 触发 周六 03:00 | `audio-cpp/Dockerfile`            |
| `unbound.yml`              | `gsc-hub/unbound:<ts>-x86_64`                                                                                                      | ubuntu         | Gitea 触发 周六 03:00 | `unbound/Dockerfile`              |
| `comfyui.yml`              | `gsc-hub/comfyui:<ts>-x86_64`                                                                                                      | pytorch        | Gitea 触发 周六 03:00 | `comfyui/Dockerfile`              |

> `gitea-runner-ubuntu.yml` 和 `gitea-runner-windows.yml` 内部已通过 `needs:` 保证 base 先于扩展构建。
> `ubuntu.yml` 与 `gitea-runner-ubuntu.yml` 构建 x86_64 与 aarch64 双架构镜像，flutter 与 unreal 扩展仅 x86_64。

### 独立工作流（无依赖，随时触发）

| Workflow                | 功能                | 说明                   |
|-------------------------|---------------------|------------------------|
| `batch-sync-image.yaml` | skopeo 批量同步镜像 | 纯镜像搬运，无构建依赖 |

### 事件驱动（不参与 Phase）

| Workflow               | 触发方式        | 说明                             |
|------------------------|-----------------|----------------------------------|
| `issue-sync-image.yml` | GitHub Issue    | 按 Issue 同步指定 DockerHub 镜像 |
| `download_file.yml`    | 手动 + URL 参数 | 下载指定 URL 并打包为镜像        |

---

## 备注

- **MAJOR 最新版本**：上游最新主版本线（可能跨大版本）的最新发布版本。
- **MINOR 最新版本**：当前使用的主版本线内的最新发布版本。
- **PATCH 最新版本**：当前使用的次版本线（major.minor）内的最新发布版本。
- 标注为 "-" 的组件使用 "latest" 或 "apt 默认最新" 策略，或为被动跟随型组件（NSIS 与 nsis_tauri_utils 跟随 cargo-packager 钉定版本），均无需主动跟踪上游版本。
- 标注为 "已是最新" 表示当前版本即为该版本线的最新版本。
- 「版本」列为代码库当前锁定的值，三个「最新版本」列为上游对应版本线的最新 GA；
  两者不一致的行需手动修改对应 Dockerfile 的 `FROM` / `ARG` / `ENV` 才能升级，
  版本号不会自动跟进。Docker CE、k3s、Android SDK Platform 36/35、
  build-tools 36/35、NDK 28、CMake 的当前版本已是所在版本线最新，但上游已有
  更新的版本线（见 MAJOR 列）。
- 当前锁定版本落后于所在版本线最新发布的组件：MirrorProxy（`v1.7.2-ext10`
  → 上游 `v1.8.3`，1.7 线为 `v1.7.3`）、Android Command-line Tools
  （`16111833` → `17093898`，即 cmdline-tools 24.0）。
- 其余组件与上游最新 GA 一致：pytorch/pytorch `2.15.0`、Node.js `26.14.0`、
  Qwen Code `0.29.3`、ComfyUI `v0.47.0`、audio.cpp `v0.9.7`、Helm `4.3.2`、
  Gitea Runner `6.1.0`、Gitea CLI `0.16.0`、GitHub CLI `2.106.0`、
  kubectl `1.37.3`、cargo-packager `0.11.8`、cargo-xwin `0.24.2`、
  JMeter `5.6.3`、Godot `4.7.2`、dumbproxy `1.52.3`、ttyd `1.7.7`、
  Flutter `3.50.1`、Rust `1.100.1`、Maven `3.10.2` 等；
  GitHub Actions 均使用主版本浮标签。
- `torchcodec` `0.17.*` 以通配补丁位锁定，构建时自动取该版本线最新补丁；
  上游已发布 `1.0.0`（cu132 索引亦已提供该版本），跨版本线升级需手动修改
  `install_pytorch.sh` 的版本约束。`torch` / `torchvision` / `torchaudio`
  由 `pytorch/pytorch` 基镜像提供，跟随基镜像 tag 变更。
- `pytorch/pytorch` 同一 torch 版本另有 `2.15.0-cuda13.2-cudnn9-runtime` 变体，
  当前基础镜像使用 `2.15.0-cuda13.4-cudnn9-runtime`，已预装 torch、torchvision、
  torchaudio（均为 `+cu134` 构建），脚本不再重复安装；`install_pytorch.sh` 只从
  `cu132` 索引补装 torchcodec（`cu134` 索引未发布该包），因此只有 torchcodec 的
  CUDA 小版本与 torch 不同，加载不受影响。「版本」列按镜像 tag 记录，版本线比较
  以 torch 版本为准。
- torchaudio 2.11 的 `_check_cuda_version()` 只比较 CUDA 主版本，基镜像与
  torchaudio 又同为 cu134；旧版为规避 cu130 / cu132 不匹配而注释该检查的兼容
  处理已移除，改由 `install_pytorch.sh` 开头的导入校验兜住加载问题。
- GitHub Actions 使用主版本浮标签（如 `actions/checkout@v7`），
  workflow 会自动跟随该主版本线的最新发布，无需逐次修改版本号。
- 标注为 "apt 默认最新" 的组件未锁定具体版本号，随 Ubuntu 仓库更新而变化。
- Apache Maven 上游 `4.0.0-rc-7` 仍为 RC 版本，按 GA 口径不计入，MAJOR 列取最新
  正式版 `3.10.2`；该版本已发布到 Maven Central 与 dlcdn，当前锁定版本已与之一致。
- Android NDK 上游 `31.0.16996043`（r31）目前只在 channel-1（预览）通道，
  按 GA 口径不计入，MAJOR 列继续取稳定通道最新的 r30（`30.0.16248370`）。
- Godot 版本由构建参数 `GODOT_VERSION` 指定（当前 `4.7.2`），须与工程内的
  `GODOT_VERSION` 及导出模板目录名（`4.7.2.stable`）保持一致；导出模板只保留
  Web 与 Windows 平台以控制镜像体积。Windows 侧的解压依赖 7-Zip。
- `unreal` 扩展镜像为工具链型（仅 x86_64，UE 官方 Linux 平台只支持 x86_64）：
  Epic 未提供免登录的 Linux 引擎分发（官方容器 `ghcr.io/epicgames/unreal-engine`
  与 GitHub 源码仓库均需 Epic 账号授权），镜像不内嵌引擎，引擎由 job 挂载或下载
  提供；镜像预置 UnrealBuildTool 运行所需的 .NET SDK `10.0.404`（构建参数
  `DOTNET_VERSION` 可覆盖）与 UE headless 运行库（X11/GL/ALSA 等）。
  Windows 版 unreal 扩展同构，参考 adamrehn/ue4-docker 的 ue4-build-prerequisites：
  从完整版 `mcr.microsoft.com/windows/server:ltsc2025` 收集 Server Core 缺失的
  DirectX/Media/OpenGL 系统 DLL，另装 DirectX Jun2010 redist 运行库、DXC
  `1.10.2611` 与 Vulkan RT `1.4.304.0`（新版 SDK 已无 Components 包）；UE 5.8
  要求 VS 2022 ≥ 17.14 / MSVC ≥ 14.38 / Windows SDK ≥ 10.0.22621，基础镜像的
  VS Build Tools 2022 已满足。
- Unreal Engine 面向 `5.8` 线（当前 `5.8.4`；`5.9` 尚未正式 GA，发布后再评估跟进）；
  5.7-5.9 时代的 Linux 编译要求为 clang `20.1.8` / 原生工具链 v26，由引擎
  `Setup.sh` 自动下载，基础镜像的 apt clang 仅作引导。
- **查询地址** 列为该行版本数据的取数页面；标注 "-" 表示跟随 apt / latest 策略，
  无上游版本可查（可在镜像内用 `apt-cache policy <包名>` 验证实际安装版本）。
- `audio.cpp` 另有模型变体 tag（如 `v0.9.2-drama3-base-small`）与应用版本同源，
  不计入版本线比较；「版本」列按 Dockerfile 中锁定的应用版本记录。当前已跟进
  上游最新 `v0.9.7`，后续升级需手动修改 `APP_VERSION`。
- `MirrorProxy` 上游仓库为 `inbjo/MirrorProxy`，自建修复版标签
  `v1.7.2-ext10`（基于上游 `v1.7.2`）用于修正上游原版问题；版本线比较仍按
  上游 `1.7.2` 计。上游 `1.7` 线最新为 `1.7.3`，并已发布 `1.8.3`
  （MAJOR 列），自建修复版尚未跟进。
- Rust 扩展镜像的 Rust 工具链已更新到 `1.100.1`（上游 stable 最新，
  2026-12-01 由 `1.96.0` 升级）；cargo-packager 预置 NSIS 缓存所用的
  NSIS 与 nsis_tauri_utils 版本写死在其源码常量里（0.11.8 钉 NSIS
  `3.9` + `nsis_tauri_utils` `0.2.1`），缓存必须与之一致。这两个组件
  被动跟随 cargo-packager，不主动跟踪上游，versions.md 三列「最新版本」
  记 "-"，禁止单独升级；2026-12-01 实测缓存单方面升到 `3.13`/`0.6.1`
  会触发「mis-hashed files」回源重下，无法直连 GitHub 的 runner 因
  超时报 os error 10060 失败。Linux 侧 AppImage 工具使用上游
  `continuous` / `apprun-old` 滚动产物，无固定版本号。
- 自建基础镜像的引用 tag 已同步为 `20261127_150040`（ubuntu）、
  `20261127_150105`（pytorch）与 `20261127_150052`（windows），与各下游
  Dockerfile 的 `FROM` 保持一致；下次 Phase 1 构建后由自动 PR 更新。
- AI 模型项目通过 git commit hash 或 tag 锁定代码版本，具体依赖（如 `requirements.txt`）在构建时从上游仓库动态拉取。
- 本仓库不存在 `requirements.txt`、`package.json`、`pom.xml`、`go.mod` 等传统依赖声明文件。
