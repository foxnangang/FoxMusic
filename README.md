# FoxMusic

多音源音乐搜索、无损下载与**边下边播**桌面工具。Windows / Linux 提供**单文件**发行版，双击即用，无需安装任何运行时。

![FoxMusic 截图](docs/screenshot.png)

## 特性

- **多音源聚合搜索**：酷我 / 网易云 / 酷狗 / QQ / 音乐库一次搜齐；结果按「歌名 + 歌手」自动去重并保留音质最优的一条；搜索中可随时点「停止」，已搜到的结果保留
- **音质与格式**：搜索前即可预选「全部 / flac / mp3 / aac / m4a / ogg / wav」；下载直链逐条实测校验（魔数 + 真实体积），自动拦截被替换的提示音与假无损，不合格自动回落可播档位
- **下载**：分片下载 + 断点续传 + 暂停 / 继续 / 取消 + 多首并行；半截文件永远带 `@` 前缀，绝不冒充完整歌曲；下载管理窗口含任务 / 历史 / 已下载三页，右键定位文件、复制文件名、删除、整理歌词
- **播放**：双击任意一行从该行起播，没下过的**边下边播**；循环四档（关 / 列表 / 单曲 / 随机），随机每轮洗牌不重复、上一首按历史回退
- **歌词**：音频 + 同名 `.lrc` 一起下；歌词浮层支持逐字跟唱（`.lrcx`）；可选双语 / 只原文 / 只译文，或直接内嵌进音频文件
- **自动更新**：启动静默检查自有更新服务器，发现新版弹窗确认 → 后台分片下载并显示进度 → SHA-256 校验 → 静默替换重启，失败自动回滚，原版本永远保留
- **匿名统计**：可选的纯计数使用统计（详见下文「数据说明」），用于持续改进
- **命令行与容器**：`foxmusic_cli` 单文件 CLI 与 Docker 镜像，适合 NAS / 服务器自动化批量下载

## 下载

| 平台 | 文件 | 说明 |
|---|---|---|
| Windows 10/11 x64 | `FoxMusic.exe` | 单文件，双击即用 |
| Linux x64 | `FoxMusic-v1.4.0-linux-x64.tar.gz` | 含图形版与 CLI；glibc ≥ 2.38 |
| Docker | 见下文 | CLI 下载器容器 |

- 官网（国内直连更快）：https://foxmusic.foxnan.com
- GitHub Releases：https://github.com/foxnangang/FoxMusic/releases

> 发行包未做代码签名：Windows 首次运行若弹出 SmartScreen 提示，选择「仍要运行」即可。

## 命令行

```bat
foxmusic_cli 周杰伦 晴天              :: 搜索并下载第 1 首（默认连歌词）
foxmusic_cli -n 3 周杰伦 晴天         :: 下载前 3 首
foxmusic_cli -s 周杰伦 晴天           :: 只搜索列出全部，不下载
foxmusic_cli -o D:\Music 晴天         :: 指定输出目录
foxmusic_cli --no-lyric 周杰伦 晴天   :: 只下音频不要歌词
foxmusic_cli --help                   :: 全部参数
```

## Docker

```bash
# 方式一：加载官方镜像包（官网 /download/foxmusic-cli-docker.tar.gz）
docker load -i foxmusic-cli-docker.tar.gz

# 方式二：本地构建（把 Linux 产物 dist/foxmusic_cli 与 docker/Dockerfile 放同一目录）
docker build -t foxmusic-cli -f docker/Dockerfile .

# 批量下载到当前目录 music/
docker run --rm -v "$PWD/music:/downloads" foxmusic-cli -n 3 -o /downloads 周杰伦 晴天

# 只搜索
docker run --rm foxmusic-cli -s 周杰伦 晴天
```

## 从源码构建

### Windows

需要运行时工具链 `v0.5.1`（Windows x64 免安装包可在官网获取，解压后把其中的 `leno.exe` 加入 `PATH`）：

```bat
leno.exe --check FoxMusic.leno          :: 静态语义检查
leno.exe FoxMusic.leno                  :: 直接运行（GUI）
leno.exe foxmusic_cli.leno 周杰伦 晴天  :: 运行 CLI
leno.exe -p --onefile FoxMusic.leno     :: 打包单文件（产物 dist\FoxMusic.exe）
```

发布门禁（打包 + 干净环境启动 + DLL 依赖扫描，缺一不可）：

```powershell
powershell -ExecutionPolicy Bypass -File tools\release.ps1
# 工具链不在 PATH 时：powershell -ExecutionPolicy Bypass -File tools\release.ps1 -ToolExe "D:\leno\leno.exe"
```

### Linux

在 Linux 上从运行时源码编译工具链（需要 gcc / make），再编译 VM 运行时：

```bash
下载运行时 v0.5.1 源码包并解压，进入解压目录：
bash build.sh        # 编译器（编译 / 打包用）
bash build_vm.sh     # VM 运行时（单文件打包依赖它）
```

然后在项目根目录：

```bash
leno --check FoxMusic.leno
leno -p --onefile FoxMusic.leno         # 产物 dist/FoxMusic（图形版）
leno -p --onefile foxmusic_cli.leno     # 产物 dist/foxmusic_cli（CLI）
```

### 回归测试

```powershell
Get-ChildItem test -Filter *.leno | % { & "leno.exe" $_.FullName }
```

共 24 个离线脚本（含随机播放、截断下载、更新校验等回归）；`test_history.leno` 与 `test_settings.leno` 会写入用户配置目录，测试后自动还原。Windows 与 Linux 双平台发版前都必须全绿。

## 自动更新

- 更新源为本项目自有服务器 `https://foxmusic.foxnan.com/api/version`（按平台返回安装包地址 / 大小 / SHA-256），境内直连无需代理；GitHub Releases 同步提供全部历史版本作手动兜底。
- 启动静默检查 + 设置里手动「检查更新」；发现新版弹「立即更新 / 稍后」。
- 下载到更新目录（Windows `%LOCALAPPDATA%\FoxMusic\update`，Linux `~/.config/FoxMusic/update`），分片下载支持断点续传，完成后按接口给出的 SHA-256 校验，不符直接丢弃。
- 校验通过后由随包更新脚本（Windows PowerShell / Linux bash）等待进程退出 → 备份旧版 → 替换 → 重启 → 3 秒存活检查；任一步失败自动回滚并通过 `result.txt` 在下次启动时告知原因。
- 限制：仅对打包后的单文件生效；程序所在目录不可写（如 `Program Files`）时会失败并保留原版本。

## 配置与数据

| 平台 | 配置目录 |
|---|---|
| Windows | `%APPDATA%\FoxMusic\`（settings.json / history.json / stats.json） |
| Linux | `$XDG_CONFIG_HOME` 或 `~/.config/FoxMusic/` |

默认下载目录为程序所在目录的 `downloads/`（可在设置里改）；缓存与更新包在配置目录下对应子目录。

## 数据说明

软件包含**纯计数**的匿名使用统计，用于长期观测用户规模与功能使用情况：

- 只上报：随机生成的设备标识（与硬件无关，本地固化）、版本号、平台、事件名与计数（启动 / 心跳 / 搜索 / 下载 / 播放 / 歌词 / 更新等）及极少数粗粒度参数（下载格式档、音源名）。
- 绝不上报：搜索关键词、歌名、歌手、本地文件路径等任何内容信息。
- 接收端按字段白名单校验，白名单之外的事件直接丢弃。

## 已知限制

- 无损音质依赖公开第三方聚合接口，存在限流、配额或停服风险；未登录账号通常只能取到 320k 音质。
- 暂无 macOS 版本。

## 免责声明

本工具仅按用户要求从各平台公开接口获取直链并保存到本地；软件本身不存储、不分发任何音频内容；下载内容的版权归各平台与权利人所有。请仅用于个人学习、试听与已购内容的备份，并在 24 小时内自行删除；请遵守各平台服务条款，勿用于任何商业用途，因使用本软件产生的一切后果由使用者自行承担。
