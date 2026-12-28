# xgo

English | [简体中文](README.zh-CN.md)

A minimal, zero-dependency CLI launcher for iOS projects on macOS. Build, install, launch, and test directly from the terminal without opening the Xcode GUI or keeping `lldb-rpc-server` resident in memory.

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

## Features

- **Zero Xcode GUI & LLDB overhead** — Builds with `xcodebuild`, installs and launches with `simctl` / `devicectl` directly.
- **Persistent project defaults** — On first run, choose a scheme and device once. Subsequent `xgo run`, `xgo build`, and `xgo test` invocations reuse that default automatically; use `xgo target` to switch.
- **Instant scheme discovery** — Reads `.xcscheme` files directly from the workspace/project instead of invoking slow `xcodebuild -list`.
- **Automatic device family filtering** — Parses `TARGETED_DEVICE_FAMILY` from `project.pbxproj` to hide incompatible iPhone or iPad destinations.
- **Unified physical & simulator support** — Discovers connected physical devices via `xcrun devicectl` and available simulators via `xcrun simctl`.
- **Xcode 27+ CAS caching** — Automatically enables Content Addressable Storage (`COMPILATION_CACHE_ENABLE_CACHING`), `/^wt` prefix mapping for multi-worktree cache sharing, and disables the index store (`COMPILER_INDEX_STORE_ENABLE=NO`, `INDEX_ENABLE_DATA_STORE=NO`) on build/test. Older Xcode versions receive only the index-store flags.
- **Built-in interactive menu** — Pure Python standard library (`termios` / `tty`) with arrow keys, `j`/`k`, direct `1`–`9` selection, `Enter`, and `Q`/`Esc`.
- **Step-by-step timing & clean errors** — Reports per-stage and total elapsed time, and preserves raw `xcodebuild` error lines when `xcpretty` is enabled.
- **Simulator slimming & memory cleanup** — Includes `xgo slim` (disables non-essential simulator background daemons) and `xgo free` (cleans up lingering `lldb-rpc-server` processes and reports booted simulator memory).

## Requirements

- macOS with Xcode Command Line Tools (`xcodebuild`, `xcrun`)
- Python 3 (standard library only; no third-party packages required)
- Optional: [`xcpretty`](https://github.com/xcpretty/xcpretty) for compact build output

## Installation

### Homebrew (recommended)

```bash
brew install nehcgnos/tap/xgo
```

To upgrade later:

```bash
brew upgrade xgo
```

### curl

```bash
curl -fsSL https://raw.githubusercontent.com/Nehcgnos/xgo/main/install.sh | bash
```

Installs to `~/.local/bin/xgo` (override with `XGO_INSTALL_DIR` or pin a tag with `XGO_REF=v0.1.0`).

### Manual

```bash
git clone git@github.com:Nehcgnos/xgo.git
cd xgo
chmod +x ./xgo
ln -sf "$PWD/xgo" ~/.local/bin/xgo
```

Ensure `~/.local/bin` is included in your `PATH`.

## Usage

Run `xgo` with no arguments inside any directory (or subdirectory) containing an `.xcworkspace` or `.xcodeproj` to open the interactive menu. In non-interactive shells, `xgo` prints usage help instead.

### Commands

| Command | Description |
| --- | --- |
| `xgo` | Open the interactive subcommand menu. |
| `xgo run` | Build, install, and launch the app (prompts for scheme/device on first run; reuses saved default thereafter). |
| `xgo target` | Interactively select and save the default scheme and device for the current project. |
| `xgo build` | Build only without installing or launching. |
| `xgo test` | Run `xcodebuild test` against the default or selected target (remembers `test_scheme` / `test_device_id` separately when overridden). |
| `xgo devices` | List connected physical devices and available simulators. |
| `xgo open <url>` | Open a DeepLink or URL in a simulator (`-l` reuses the project default simulator). |
| `xgo slim [udid]` | Disable non-essential background daemons on a simulator and reboot it. |
| `xgo free` | Terminate lingering `lldb-rpc-server` processes and print booted simulator memory usage. |

### Common Options

Available on `run`, `target`, `build`, and `test`:

| Flag | Description |
| --- | --- |
| `-d`, `--device` | Re-select the device and update the saved default. |
| `-s`, `--scheme [NAME]` | Specify or re-select the scheme and update the saved default. |
| `-c`, `--configuration <CFG>` | Build configuration (defaults to last used or `Debug`). |
| `--all-schemes` | Include all workspace schemes (e.g., CocoaPods) via `xcodebuild -list`. |
| `--all-devices` | Include disconnected paired physical devices and skip device-family filtering. |
| `--dry-run` | Print the commands that would run without executing them. |
| `--no-pretty` | Stream raw `xcodebuild` output instead of piping through `xcpretty`. |
| `-l`, `--last` | Kept for compatibility (auto-reuse is the default behavior). `xgo run last` and `xgo runlast` are also accepted aliases. |

Additional command-specific options:

- `xgo run --no-open-sim` — Do not bring `Simulator.app` / `DeviceHub.app` to the foreground on launch.
- `xgo test --only <ID>` — Pass `-only-testing:<ID>` (repeatable).
- `xgo test --skip <ID>` — Pass `-skip-testing:<ID>` (repeatable).
- `xgo test --test-plan <NAME>` — Specify an Xcode Test Plan.
- `xgo test --without-building` — Run `test-without-building` (skips CAS compilation flags).
- `xgo test --result-bundle <PATH>` — Write results to an `.xcresult` bundle.

## Examples

```bash
# First time in a project: pick scheme and device, then build and launch
xgo run

# Switch default scheme/device for the current project
xgo target

# Run a single unit test without re-prompting
xgo test --only MyAppTests/AuthTests/testLogin

# Inspect the generated xcodebuild command without running it
xgo run --dry-run

# Slim an unused simulator and check running memory
xgo slim
xgo free
```

## Notes & Configuration

- **State storage**: Per-project defaults are stored in `~/.config/xgo/state.json` keyed by the resolved project root path, keeping repositories clean.
- **DerivedData**: Uses Xcode's default `DerivedData` location so incremental builds remain shared with Xcode.
- **Xcode 27+ support**: Automatically detects `DeviceHub.app` (replacing `Simulator.app`) and includes a timeout fallback to `SpringBoard` / `CoreSimulator.bridge` readiness checks when `simctl bootstatus -b` hangs on slimmed iOS 27.0 simulators.
- **Simulator slimming (`xgo slim`)**: Writes persistent per-device `launchctl disable` entries. Tested on iOS 27.0; services required for system stability and app installation (such as `com.apple.sleepd`, `com.apple.cloudd`, `com.apple.nanoregistrylaunchd`, and `com.apple.appconduitd`) are intentionally excluded. To re-enable a service on a simulator:
  ```bash
  xcrun simctl spawn <UDID> launchctl enable system/<label>
  xcrun simctl shutdown <UDID> && xcrun simctl boot <UDID>
  ```
- **Color output**: Respects `NO_COLOR` and disables ANSI escapes automatically when stdout/stderr is not a TTY.
