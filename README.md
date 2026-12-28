# xgo

极简 iOS 快捷启动 CLI：在任意 iOS 项目目录内运行 `xgo`，交互选择模拟器 / 真机并自动记住上次选择，全程**绕开 Xcode GUI 和 `lldb-rpc-server`**。

## 安装

已软链到 `~/.local/bin/xgo`：

```bash
chmod +x /Users/nehcgnos/Developer/Shopcider/xgo/xgo
ln -sf /Users/nehcgnos/Developer/Shopcider/xgo/xgo ~/.local/bin/xgo
```

依赖：macOS、Xcode CLI (`xcodebuild` / `xcrun`)、Python 3（纯标准库，零第三方依赖，内置方向键/数字键交互菜单）；可选 `xcpretty`（精简编译输出）。

## 二级指令

直接运行 `xgo` 会弹出二级命令列表选择（非交互终端则打印帮助）。**首次 `xgo run` 会让你选择 scheme 和设备并保存；之后 `xgo run` / `xgo build` / `xgo test` 直接用默认目标开跑，想换目标用 `xgo target`。**

```bash
xgo                           # 弹出二级命令菜单

# 运行（编译 + 安装 + 启动，无 LLDB）
xgo run                       # 首次选择目标，之后直接秒跑默认目标
xgo run -d                    # 临时重新选设备并更新默认
xgo run -s [MyScheme]         # 重新选 / 指定 scheme 并更新默认
xgo run -c Release            # 指定配置（默认沿用上次或 Debug）
xgo run --no-open-sim         # 模拟器启动时不自动置顶 Simulator / DeviceHub

# 切换默认目标
xgo target                    # 选择并保存默认 scheme 和设备

# 仅编译
xgo build [-d] [-s NAME] [-c CFG]

# 运行测试（默认沿用已选目标，也可通过 -s / -d 单独记住测试目标）
xgo test
xgo test --only MyTests/LoginTests/testSuccess
xgo test --only MyTests --skip MyTests/SlowTests
xgo test --test-plan Smoke --without-building
xgo test --result-bundle ./build/result.xcresult

# 设备与工具
xgo devices                   # 列出当前可用真机与模拟器
xgo devices --all-devices
xgo open myapp://home         # 在模拟器打开 DeepLink（加 -l 直开默认模拟器）
xgo slim [UDID]               # 精简模拟器后台并重启（保留 sleepd 与 installd 依赖）
xgo free                      # 清理残留 lldb-rpc-server 并查看模拟器内存
```

所有 `run` / `build` / `test` 命令均支持 `--dry-run`（仅打印命令）、`--no-pretty`（原始 `xcodebuild` 输出）、`--all-schemes`（含 CocoaPods scheme）、`--all-devices`（含离线已配对真机）。

## 性能与状态

- **秒开 scheme 列表**：优先直接读取 `.xcscheme` 文件，不启动慢吞吞的 `xcodebuild -list`。
- **自动过滤不兼容设备**：按 `TARGETED_DEVICE_FAMILY` 自动筛选 iPhone / iPad。
- **耗时统计**：`run` / `build` / `test` 完成后打印各阶段与总耗时。
- **状态记录**：保存在 `~/.config/xgo/state.json`（按项目根目录索引，不污染业务仓库）。
- **构建缓存**：检测到 Xcode ≥ 27 时自动启用 CAS 编译缓存（`~/Library/Developer/Xcode/DerivedData/CompilationCache.noindex`）+ `/^wt` 前缀映射；所有 Xcode 版本都会关闭索引（`COMPILER_INDEX_STORE_ENABLE=NO`、`INDEX_ENABLE_DATA_STORE=NO`）。复用 Xcode 默认 `DerivedData`，暂不集成 `xcslot`。
