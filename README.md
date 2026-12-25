# FoxMusic

多音源音乐搜索、**边下边播**与下载工具。Windows x64 提供**单文件**发行版，双击即用，无需安装运行时。

![FoxMusic 截图](docs/screenshot.png)

## 下载

前往 [Releases](../../releases) 下载 `FoxMusic.exe`（Windows x64，单文件，内嵌原生库与资源，首次运行解包到用户缓存目录）。

> 未代码签名，首次运行 Windows SmartScreen 可能提示「未知发布者」，选择「仍要运行」即可。

## 功能

- **多音源搜索**：酷我 / 网易云 / 酷狗 / QQ / 音乐库一起搜；可按歌名、歌手、专辑筛选；搜索中可随时「停止」并保留已找到的结果
- **结果去重**：按「歌名 + 歌手」合并多源重复项，优先保留音质最好的那一首（设置里可关闭）
- **格式筛选**：搜索前即可预选 flac / mp3 / aac / m4a / ogg / wav（默认「全部格式」）；搜不到会提示换回「全部格式」
- **下载**：Range 分片 + 断点续传 + 暂停 / 继续 / 取消 + 多首并行；可只下歌词
- **播放**：内置播放条与歌词浮层（逐字 / 译文 / 纯文本都能放）；双击任意一行 = 从这一行起播，没下过的**边下边播**
- **下载管理**：下载窗口分「任务 / 历史 / 已下载」三页，右键可定位文件、复制文件名、删除、整理歌词
- **歌词**：双语 / 只要原文 / 只要译文；`.lrc` 不带逐字标签（跟唱用的逐字时间另存 `.lrcx`）
- **文件名**：歌名 - 歌手 / 歌手 - 歌名 可切换，已下载文件支持批量改名
- **界面**：字号三档（小 / 标准 / 大）；设置、关于、确认框都是窗口内浮层
- **自动更新**：启动静默检查 + 设置里「检查更新」；发现新版弹窗确认 → 后台分片下载并显示进度 → SHA-256 校验 → 「立即重启更新」由外部脚本等待退出、替换 exe 并重启（失败自动回滚，原版本保留）
- **命令行**：`foxmusic_cli.leno` 目前仅支持酷我（音频 + 歌词）

> 首次启动默认勾选「酷我 + 网易云」、每源 10 条；上游 v0.2.10 的「榜单」页已退役，咪咕音源未移植；旧版「重试隐藏」已收进结果右键菜单。

## 从源码运行与打包

源码为 `.leno` 脚本，构建需要配套运行时工具链（`v0.5.1`，含 `leno_module/` 模块目录）。Windows x64 免安装包：[官网下载页](https://s4.v100.vip:19416/download.html) / [Gitee 发行页](https://gitee.com/cheng8214/LenoLang/releases/tag/v0.5.1)（`v0.5.1-win64.zip`，SHA256 `9ff9a74099c14439c1483e4d8a206f38020dd4e2cc3a31844f021fb4d2a4a292`）。Linux 需 gcc 从源码自编。

将压缩包解压后把 `leno.exe` 所在目录加入 `PATH`（或传给下方脚本的 `-ToolExe`）：

```bat
:: 静态语义检查
leno.exe --check FoxMusic.leno

:: GUI
leno.exe FoxMusic.leno

:: CLI（当前支持酷我）
leno.exe foxmusic_cli.leno 周杰伦 晴天

:: 打包单文件（产物在 dist\FoxMusic.exe）
leno.exe -p --onefile FoxMusic.leno
```

CLI 其它用法：`-n 3` 下前三首、`-s` 只搜索、`-o D:\Music` 指定目录、`--lyric-only` 只下歌词、`--help` 看全部。

发布门禁（打包 + 干净环境启动 + DLL 依赖扫描）：

```powershell
powershell -ExecutionPolicy Bypass -File tools\release.ps1
# 工具链不在 PATH 时：powershell -ExecutionPolicy Bypass -File tools\release.ps1 -ToolExe "D:\leno\leno.exe"
```

## 自动更新

- 启动后静默查询 GitHub 最新 Release；也可在「设置 → 软件更新」手动「检查更新」。
- 发现新版本时主界面弹「立即更新 / 稍后」：确认后后台分片下载 `FoxMusic.exe` 到 `%LOCALAPPDATA%\FoxMusic\update\`，
  状态栏与进度条显示百分比；下载完成后按 GitHub API 提供的 `sha256` 摘要校验，不符直接丢弃。
- 校验通过后弹「立即重启更新 / 稍后」：确认后把随包资源 `updater/updater.ps1`、`updater/launch.vbs` 写到更新目录，
  以隐藏窗口启动 `wscript` → 主程序保存设置并退出 → 脚本等待进程退出、把旧 exe 改名为 `FoxMusic.exe.old`、
  复制新 exe 并就位启动 → 3 秒内新进程存活则清理备份与安装包；任一步失败自动回滚并用 `result.txt` 告知下次启动。
- 新版首次启动会在状态栏提示「已自动更新到 vX.Y.Z」或上次失败原因；更新目录下的 `updater.log` 记录替换 / 启动过程（排错用）。
- 限制：仅对打包后的 `FoxMusic.exe` 生效；程序所在目录不可写（如 `Program Files`）或 GitHub 不可达时会失败并回退到原版本，
  可到 Releases 手动下载。更新包与主程序均未做代码签名。
- 无头自检：`DUPDATE=1` 启动 ⇒ 发现新版自动下载并自动重启安装（用于验证全链路）。

## 配置文件

| 平台 | 路径 |
|---|---|
| Windows | `%APPDATA%\FoxMusic\settings.json`、`history.json` |
| Linux / macOS | `$XDG_CONFIG_HOME` 或 `~/.config/FoxMusic/` |

默认下载目录为程序所在目录下的 `downloads/`，试听缓存默认在 `downloads/试听缓存/`（均可在设置里改）。

## 回归测试

```powershell
Get-ChildItem test -Filter *.leno | % { & "leno.exe" $_.FullName }
```

共 22 个离线脚本（含 `test_update.leno` 版本比较 / 摘要 / 文件哈希回归）；`test_history.leno` 与 `test_settings.leno` 会写入用户配置目录，测试后自动还原。

## 已知限制

- 无损音质主要依赖公开第三方聚合接口（`music.qinglvai.top`、`api.vkeys.cn`、`api.baka.plus`、`musicapi.haitangw.net`、`yinyueku.cn`），存在每日配额、限流或停服风险；未登录/非会员通过官方接口通常只能拿到 320k mp3。
- 无账号、云歌单同步与移动端；当前仅提供 Windows x64 预编译单文件；更新仅支持 Windows 下打包后的 `FoxMusic.exe`。

## 许可与致谢

- 本项目沿用 **Apache-2.0**，完整文本见 [LICENSE](LICENSE)，衍生与署名信息见 [NOTICE](NOTICE)。
- 第三方组件与版权归属见 [NOTICE](NOTICE)。
- **免责声明**：本工具仅按用户要求从各平台网页端 / 移动端接口取直链并保存到本地；不提供内容分发，软件本身不含任何音频；下载内容版权归各平台与权利人所有，请仅用于个人学习、试听与已购内容的备份并在 24 小时内删除；请遵守各平台服务条款、勿用于商业用途，因使用产生的后果由使用者自行承担。
