# SnapClip

> **English** | [Español](README.es.md)

A lightweight, native macOS menu bar screenshot utility inspired by the effortless **ShareX** workflow on Windows: **drag to capture a region → auto-save to a `YYYY/MM` folder → instantly copy to your clipboard**.

Built in pure Swift with zero external dependencies. Universal Binary (**Apple Silicon + Intel**), ~800 KB, localized in **English** and **Spanish**.

![macOS 13+](https://img.shields.io/badge/macOS-13%2B-14595e?style=flat-square)
![Universal Binary](https://img.shields.io/badge/Arch-arm64%20%2B%20x86__64-14595e?style=flat-square)
![License: MIT](https://img.shields.io/badge/License-MIT-green?style=flat-square)

---

## Why SnapClip?

On macOS, `⌘⇧4` saves to disk *or* `⌃⌘⇧4` copies to the clipboard — never both at once, and never neatly organized by year and month. If you're used to **ShareX** on Windows, SnapClip brings that exact muscle memory to macOS without bloat, subscriptions, or background daemons.

## Features

- **Save + Copy simultaneously** — Every region capture is saved to disk and immediately copied to the clipboard (`PNG` + `TIFF`) so you can hit `⌘V` anywhere (Slack, WhatsApp, Notion, Figma, Mail, browsers).
- **Automatic `YYYY/MM` folder organization** — Captures are organized dynamically by current year and month (e.g. `~/Pictures/Screenshots/2026/12/Screenshot_2026-12-14_17-15-02.png`).
- **Custom global shortcut** — Defaults to **`⌥⇧4`** (leaves macOS's native `⌘⇧4` untouched) and includes an interactive shortcut recorder in the menu bar.
- **Zero-clutter menu bar UI** — Lives quietly in the menu bar (`LSUIElement`) with quick access to re-copy or reveal your last capture, open the current month's folder, switch base folder (including **iCloud Drive** to sync across Apple devices), toggle `PNG`/`JPG`, mute capture sound, and **Launch at Login**.
- **Cancel cleanly** — Press `Esc` during selection to abort without creating empty files or overwriting your clipboard. Press `Space` during selection to switch to window capture mode.
- **Native & Bilingual** — Automatically adapts to **English** or **Spanish** based on your macOS language settings.

---

## Installation

### Option 1: Download the prebuilt app (Recommended)
1. Download `SnapClip-1.0.0-universal.zip` from the [Releases](https://github.com/gabotonatiu/SnapClip/releases) page.
2. Unzip and drag **`SnapClip.app`** into your **`/Applications`** folder.
3. Open **SnapClip** (on first launch, since it's ad-hoc signed rather than notarized with a paid Apple Developer ID, right-click → **Open** or allow it in **System Settings → Privacy & Security**).
4. On your first screenshot (`⌥⇧4`), macOS will prompt for **Screen Recording** permission — enable it for SnapClip and reopen the app.
5. *(Optional)* Enable **Launch at Login** from the SnapClip menu bar icon.

### Option 2: Build from source
Requires macOS 13+ with Xcode Command Line Tools (`xcode-select --install`).

```zsh
git clone https://github.com/gabotonatiu/SnapClip.git
cd SnapClip
./build.sh
```

The compiled Universal Binary will be created at `build/SnapClip.app`.

---

## Syncing Across Apple Devices

Want your screenshots available on your iPhone, iPad, and other Macs? Click the SnapClip menu bar icon → **Change Base Folder…** and pick any folder inside **iCloud Drive**. SnapClip will automatically keep organizing captures into `YYYY/MM/` there.

---

## Project Structure

```text
SnapClip/
├── Sources/
│   ├── SnapClipApp.swift            # Menu bar UI and app lifecycle
│   ├── CaptureEngine.swift          # screencapture runner, YYYY/MM paths, clipboard writer
│   ├── HotKeyManager.swift          # Global hotkey via Carbon RegisterEventHotKey
│   ├── HotKeyRecorderWindow.swift   # Interactive shortcut recorder window
│   ├── SettingsStore.swift          # UserDefaults persistence + SMAppService Launch at Login
│   └── Localization.swift           # Lightweight NSLocalizedString helper
├── Resources/
│   ├── Info.plist
│   ├── en.lproj/                    # English strings
│   └── es.lproj/                    # Spanish strings
├── scripts/
│   └── generate_icon.swift          # Programmatic .icns generator (CoreGraphics)
└── build.sh                         # Zero-dependency Universal Binary build script
```

---

## Contributing

Contributions, translations, bug reports, and feature ideas are very welcome! See [CONTRIBUTING.md](CONTRIBUTING.md) to get started.

## License

Released under the [MIT License](LICENSE) — completely free to use, modify, and distribute.
