# escape=`

# Windows Server Core + Git + VS Build Tools，不含 Flutter SDK
# 供 Flutter Windows 构建镜像继承
FROM ghcr.io/ganecheng/windows-base-image:20261209_211105-x86_64

# 以 ContainerAdministrator 构建和运行
USER ContainerAdministrator

SHELL ["powershell", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';"]

# 将 ContainerAdministrator 加入 Administrators 组
RUN Add-LocalGroupMember -Group "Administrators" -Member "ContainerAdministrator" 2>$null; $LASTEXITCODE = 0

# 启用 TLS 1.2
RUN $path = 'HKLM:\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL\Protocols\TLS 1.2'; `
    foreach ($side in @('Client', 'Server')) { `
      New-Item -Path \"$path\$side\" -Force | Out-Null; `
      Set-ItemProperty -Path \"$path\$side\" -Name 'DisabledByDefault' -Value 0 -Type DWord; `
      Set-ItemProperty -Path \"$path\$side\" -Name 'Enabled' -Value 1 -Type DWord `
    }

# 更新根证书
RUN certutil -generateSSTFromWU C:\roots.sst | Out-Null; `
    certutil -addstore -f root C:\roots.sst | Out-Null; `
    Remove-Item C:\roots.sst -Force

# PS 5.1 在 $ErrorActionPreference='Stop' 下会将原生命令 stderr 升级为终止性错误
RUN choco install powershell-core -y --no-progress; `
    $env:PATH = [Environment]::GetEnvironmentVariable('PATH', 'Machine'); `
    pwsh --version

SHELL ["pwsh", "-NoLogo", "-NoProfile", "-Command", "$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue';"]

# 启用开发者模式以允许创建符号链接
RUN New-Item -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" -Force | Out-Null; `
    Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock" `
      -Name "AllowDevelopmentWithoutDevLicense" -Value 1 -Type DWord; `
    $testDir = Join-Path $env:TEMP 'symlink_test_target'; `
    $testLink = Join-Path $env:TEMP 'symlink_test_link'; `
    New-Item -ItemType Directory -Path $testDir -Force | Out-Null; `
    if (Test-Path $testLink) { Remove-Item $testLink -Force }; `
    New-Item -ItemType SymbolicLink -Path $testLink -Target $testDir | Out-Null; `
    if (Test-Path $testLink) { Write-Host 'Symlink creation: OK' } else { throw 'Symlink creation failed' }; `
    Remove-Item $testLink, $testDir -Force -ErrorAction SilentlyContinue

# 安装 Git for Windows（含 Git Bash / MSYS2）
RUN choco install git -y --no-progress; `
    $p = [Environment]::GetEnvironmentVariable('PATH', 'Machine'); `
    [Environment]::SetEnvironmentVariable('PATH', \"$p;C:\Program Files\Git\bin\", 'Machine'); `
    $env:PATH = [Environment]::GetEnvironmentVariable('PATH', 'Machine'); `
    git --version; `
    bash -c 'echo Git Bash OK'

# 启用 Win32 长路径（注册表；构建期写入随镜像层持久化），并让 git 支持长路径
# 用途：自建 runner 的 workspace（C:\data\cache\actions\<hash>\hostexecutor）路径较深，
#       上游构建钩子/解压与 git 操作都会受 MAX_PATH 限制
RUN New-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' `
      -Name 'LongPathsEnabled' -Value 1 -PropertyType DWord -Force | Out-Null; `
    git config --system core.longpaths true; `
    (Get-ItemProperty -Path 'HKLM:\SYSTEM\CurrentControlSet\Control\FileSystem' -Name 'LongPathsEnabled').LongPathsEnabled; `
    git config --system --get core.longpaths

# 移除可能导致循环引用的 system include.path；键不存在时 --unset-all 非零退出，需重置 $LASTEXITCODE
RUN $env:GIT_CONFIG_NOSYSTEM=1; git config --system --unset-all include.path; $LASTEXITCODE = 0

# 安装 NuGet
RUN choco install nuget.commandline -y --no-progress; `
    nuget help | Select-Object -First 1

# 安装 ATL 组件（flutter_local_notifications_windows 等原生插件的 plugin.cpp 需要 atlbase.h）
# 两个坑：① vs_installer.exe 是 GUI 子系统程序，PowerShell 的调用运算符不会等它结束（$LASTEXITCODE 保持为空，
# 会误判为失败），必须用 Start-Process -Wait 阻塞到安装完成才能拿到真实退出码；
# ② --wait 不是 modify 子命令的合法参数，传了会以 87（ERROR_INVALID_PARAMETER）直接退出
RUN $vswhere = \"${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe\"; `
    $installPath = (& $vswhere -products * -all -property installationPath | Select-Object -First 1).Trim(); `
    if (-not $installPath) { throw '未找到 Visual Studio 安装路径' }; `
    Write-Host \"VS installPath: $installPath\"; `
    $installer = \"${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vs_installer.exe\"; `
    if (-not (Test-Path $installer)) { throw \"未找到 vs_installer.exe: $installer\" }; `
    $installArgs = 'modify --installPath \"{0}\" --add Microsoft.VisualStudio.Component.VC.ATL --quiet --norestart' -f $installPath; `
    $proc = Start-Process -FilePath $installer -ArgumentList $installArgs -Wait -PassThru; `
    Write-Host \"vs_installer 退出码: $($proc.ExitCode)\"; `
    if ($proc.ExitCode -ne 0 -and $proc.ExitCode -ne 3010) { `
      Get-ChildItem $env:TEMP -Filter 'dd_*.log' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1 | ForEach-Object { Write-Host \"--- $($_.Name)\"; Get-Content $_.FullName -Tail 30 -ErrorAction SilentlyContinue }; `
      throw \"ATL 组件安装失败, 退出码 $($proc.ExitCode)\" }; `
    $atl = $null; `
    for ($i = 0; $i -lt 12 -and -not $atl; $i++) { `
      $atl = Get-ChildItem \"$installPath\VC\Tools\MSVC\*\atlmfc\include\atlbase.h\" -ErrorAction SilentlyContinue; `
      if (-not $atl) { Start-Sleep -Seconds 5 } `
    }; `
    if (-not $atl) { throw 'ATL 安装后仍未找到 atlbase.h' } else { \"ATL: $($atl.FullName)\" }

# 打印 VS Build Tools 相关组件版本，确认安装成功
RUN $vswhere = \"${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe\"; `
    $installs = & $vswhere -products * -all -format json | ConvertFrom-Json; `
    $installs | ForEach-Object { \"VS: $($_.displayName) $($_.installationVersion)\" }; `
    $cl = Get-ChildItem 'C:\Program Files (x86)\Microsoft Visual Studio\2022\*\VC\Tools\MSVC\*\bin\Hostx64\x64\cl.exe' -ErrorAction SilentlyContinue; `
    if ($cl) { $cl | ForEach-Object { \"VC.Tools: $($_.Directory.Parent.Parent.Parent.Name)\" } } else { \"VC.Tools: 未找到\" }; `
    $sdk = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\Include' -Directory -ErrorAction SilentlyContinue; `
    if ($sdk) { $sdk | ForEach-Object { \"Windows SDK: $($_.Name)\" } } else { \"Windows SDK: 未找到\" }; `
    $cmake = Test-Path 'C:\Program Files (x86)\Microsoft Visual Studio\2022\*\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe'; `
    \"CMake: $(if ($cmake) { '已安装' } else { '未找到' })\"

ENTRYPOINT []
CMD ["pwsh", "-NoLogo", "-NoProfile"]
