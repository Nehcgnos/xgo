# xgo

[English](README.md) | 简体中文

面向 macOS 的极简、零第三方依赖 iOS 项目快捷启动 CLI。直接从终端完成编译、安装、启动与测试，全程无需打开 Xcode GUI，也不会常驻 `lldb-rpc-server`。

```text
  __  __  __ _  ___
  \ \/ / / _` |/ _ \
   >  < | (_| | (_) |   MyApp.xcworkspace
  /_/\_\ \__, |\___/    Fast iOS launcher · No Xcode GUI · No LLDB
         |___/

  ▸ 1. Run       MyApp · iPhone 14 Pro
    2. Target    Change default target
    3. Build     Compile only without installing
    4. Test      Run xcodebuild test on device
    5. Devices   List physical devices and simulators
    6. Open      Open a DeepLink URL in simulator
    7. Slim      Trim simulator background daemons
    8. Free      Kill lldb-rpc-server and inspect RAM

  ↑↓  |  Enter  |  1-8  |  Q Quit
```

## 核心特性

- **绕开 Xcode GUI 与 LLDB** — 通过 `xcodebuild` 编译，直接用 `simctl` / `devicectl` 安装并启动应用。
- **记住项目默认目标** — 首次运行选择一次 scheme 与设备，之后的 `xgo run`、`xgo build`、`xgo test` 自动沿用默认目标；需要切换时执行 `xgo target`。
- **毫秒级 Scheme 读取** — 直接解析工程下的 `.xcscheme` 文件，避免慢速调用 `xcodebuild -list`。
- **自动过滤不兼容设备** — 读取 `project.pbxproj` 中的 `TARGETED_DEVICE_FAMILY`，自动隐藏不匹配的 iPhone / iPad 设备。
- **统一管理真机与模拟器** — 同时识别 `xcrun devicectl` 已连接真机与 `xcrun simctl` 可用模拟器。
- **Xcode 27+ CAS 编译缓存** — 检测到 Xcode ≥ 27 时自动启用内容寻址缓存（`COMPILATION_CACHE_ENABLE_CACHING`）、多 worktree 共享的 `/^wt` 前缀映射，并关闭索引（`COMPILER_INDEX_STORE_ENABLE=NO`、`INDEX_ENABLE_DATA_STORE=NO`）。老版本 Xcode 仅传入关索引参数。
- **原生内联交互菜单** — 基于 Python 标准库（`termios` / `tty`），支持方向键、`j`/`k`、`1`–`9` 数字直选、`Enter` 确认、`Q`/`Esc` 退出。
- **分阶段耗时与错误透传** — 完成后输出各阶段与总耗时；启用 `xcpretty` 编译失败时仍会保留关键 `xcodebuild` 报错行。
- **模拟器精简与内存清理** — 内置 `xgo slim`（禁用非必要后台服务）与 `xgo free`（清理残留 `lldb-rpc-server` 并查看运行中模拟器内存）。

## 环境要求

- macOS，已安装 Xcode Command Line Tools（`xcodebuild`、`xcrun`）
- Python 3（仅使用标准库，无需安装任何第三方包）
- 可选：[`xcpretty`](https://github.com/xcpretty/xcpretty)（用于精简编译输出）

## 安装

### Homebrew（推荐）

```bash
brew install nehcgnos/tap/xgo
```

后续升级：

```bash
brew upgrade xgo
```

### curl 一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/Nehcgnos/xgo/main/install.sh | bash
```

默认安装到 `~/.local/bin/xgo`（可通过 `XGO_INSTALL_DIR` 自定义目录，或通过 `XGO_REF=v0.1.0` 指定版本）。

### 手动安装

```bash
git clone git@github.com:Nehcgnos/xgo.git
cd xgo
chmod +x ./xgo
ln -sf "$PWD/xgo" ~/.local/bin/xgo
```

请确保 `~/.local/bin` 已加入环境变量 `PATH`。

## 使用方法

在任意包含 `.xcworkspace` 或 `.xcodeproj` 的目录（或其子目录）中直接执行 `xgo` 即可打开交互菜单；在非交互环境下会自动打印帮助信息。

### 子命令

| 命令 | 说明 |
| --- | --- |
| `xgo` | 打开二级交互菜单。 |
| `xgo run` | 编译、安装并启动应用（首次提示选择 scheme 与设备，后续自动沿用默认目标）。 |
| `xgo target` | 交互选择并保存当前项目的默认 scheme 与设备。 |
| `xgo build` | 仅编译，不安装或启动。 |
| `xgo test` | 在默认或选定目标上运行 `xcodebuild test`（显式覆盖时独立记忆 `test_scheme` / `test_device_id`）。 |
| `xgo devices` | 列出当前已连接的真机与可用模拟器。 |
| `xgo open <url>` | 在模拟器中打开 DeepLink 或 URL（加 `-l` 直接使用项目默认模拟器）。 |
| `xgo slim [udid]` | 禁用模拟器非必要后台服务并重启。 |
| `xgo free` | 清理残留 `lldb-rpc-server` 进程并查看运行中模拟器的内存占用。 |

### 通用参数

适用于 `run`、`target`、`build`、`test`：

| 参数 | 说明 |
| --- | --- |
| `-d`, `--device` | 重新选择设备并更新默认配置。 |
| `-s`, `--scheme [NAME]` | 指定或重新选择 scheme 并更新默认配置。 |
| `-c`, `--configuration <CFG>` | 指定构建配置（默认沿用上次或 `Debug`）。 |
| `--all-schemes` | 调用 `xcodebuild -list` 列出包含 CocoaPods 在内的全部 scheme。 |
| `--all-devices` | 显示未连接的已配对真机，并跳过 `TARGETED_DEVICE_FAMILY` 过滤。 |
| `--dry-run` | 仅打印将要执行的命令，不实际运行。 |
| `--no-pretty` | 不经过 `xcpretty`，直接输出原始 `xcodebuild` 日志。 |
| `-l`, `--last` | 为兼容保留（当前默认即沿用上次目标）；同时兼容 `xgo run last` 与 `xgo runlast`。 |

特定子命令附加参数：

- `xgo run --no-open-sim` — 启动模拟器时不自动置顶 `Simulator.app` / `DeviceHub.app`。
- `xgo test --only <ID>` — 传递 `-only-testing:<ID>`（可重复）。
- `xgo test --skip <ID>` — 传递 `-skip-testing:<ID>`（可重复）。
- `xgo test --test-plan <NAME>` — 指定 Xcode Test Plan。
- `xgo test --without-building` — 使用 `test-without-building`（不附加 CAS 编译参数）。
- `xgo test --result-bundle <PATH>` — 指定 `.xcresult` 输出路径。

## 示例

```bash
# 首次进入项目：选择 scheme 和设备后编译启动
xgo run

# 切换当前项目的默认 scheme / 设备
xgo target

# 直接运行单个测试（沿用默认目标）
xgo test --only MyAppTests/AuthTests/testLogin

# 预览实际执行的 xcodebuild 命令
xgo run --dry-run

# 精简模拟器并查看当前内存占用
xgo slim
xgo free
```

## 说明与配置

- **状态文件**：各项目默认配置保存在 `~/.config/xgo/state.json`（按项目真实根目录路径索引），不会污染业务仓库。
- **DerivedData**：复用 Xcode 默认 `DerivedData` 目录，与 Xcode 共享增量构建缓存。
- **Xcode 27+ 适配**：自动识别 `DeviceHub.app`（替代 `Simulator.app`）；针对精简后 iOS 27.0 模拟器偶发 `simctl bootstatus -b` 卡住的问题，内置超时并回退检测 `SpringBoard` 与 `CoreSimulator.bridge` 就绪状态。
- **模拟器精简（`xgo slim`）**：通过 `launchctl disable` 持久化写入单台模拟器。已在 iOS 27.0 实测，并排除影响稳定性和安装流程的依赖服务（如 `com.apple.sleepd`、`com.apple.cloudd`、`com.apple.nanoregistrylaunchd`、`com.apple.appconduitd`）。如需恢复某项服务：
  ```bash
  xcrun simctl spawn <UDID> launchctl enable system/<label>
  xcrun simctl shutdown <UDID> && xcrun simctl boot <UDID>
  ```
- **终端着色**：自动遵守 `NO_COLOR`，在非 TTY 输出时自动去除 ANSI 转义码。
