# irun

极简 iOS 快捷启动 CLI：在任意 iOS 项目目录内运行 `irun`，交互选择模拟器 / 真机并自动记住上次选择，全程**绕开 Xcode GUI 和 `lldb-rpc-server`**。

## 安装

已软链到 `~/.local/bin/irun`：

```bash
chmod +x /Users/nehcgnos/Developer/Shopcider/irun/irun
ln -sf /Users/nehcgnos/Developer/Shopcider/irun/irun ~/.local/bin/irun
```

依赖：macOS、Xcode CLI (`xcodebuild` / `xcrun`)、Python 3（标准库，无第三方包）；可选 `fzf`（交互弹窗，未装时自动回退数字选择）和 `xcpretty`（精简编译输出）。

## 二级指令

直接运行 `irun` 会弹出二级命令列表选择（非交互终端则打印帮助）：

```bash
irun                          # 弹出二级命令菜单

# 运行（编译 + 安装 + 启动，无 LLDB）
irun run                      # 自动沿用上次 scheme，只弹窗选设备（回车即上次默认）
irun run -l                   # 连设备弹窗也跳过，直接秒跑
irun run -s                   # 重新选择 scheme（选完会记住）
irun run -s MyScheme          # 直接指定并记住 scheme
irun run -c Release           # 指定配置（默认沿用上次或 Debug）
irun run --no-open-sim        # 模拟器启动时不自动置顶 Simulator.app

# 仅编译
irun build [-l] [-s NAME] [-c CFG]

# 运行测试（支持独立记忆 test_scheme / test_device_id）
irun test
irun test -l
irun test --only MyTests/LoginTests/testSuccess
irun test --only MyTests --skip MyTests/SlowTests
irun test --test-plan Smoke --without-building
irun test --result-bundle ./build/result.xcresult

# 设备与工具
irun devices              # 列出当前可用真机与模拟器
irun devices --all-devices
irun open myapp://home    # 在模拟器打开 DeepLink（加 -l 直开上次模拟器）
irun slim [UDID]          # 精简模拟器后台并重启（保留 sleepd 防死循环）
irun free                 # 清理残留 lldb-rpc-server 并查看模拟器内存
```

所有 `run` / `build` / `test` 命令均支持 `--dry-run`（仅打印命令）、`--no-pretty`（原始 `xcodebuild` 输出）、`--all-schemes`（含 CocoaPods scheme）、`--all-devices`（含离线已配对真机）。

## 性能与状态

- **秒开 scheme 列表**：优先直接读取 `.xcscheme` 文件，不启动慢吞吞的 `xcodebuild -list`。
- **状态记录**：保存在 `~/.config/irun/state.json`（按项目根目录索引，不污染业务仓库）。
- **构建缓存**：复用 Xcode 默认 `DerivedData`，不额外占第二份缓存；暂不集成 `xcslot`。
