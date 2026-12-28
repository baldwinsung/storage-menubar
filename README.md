<p align="center">
  <img src="screenshots/banner.png" alt="StorageMenuBar: How full is your Mac? One glance at the menu bar." width="100%">
</p>

<div align="center">

[![Release](https://img.shields.io/github/v/release/baldwinsung/storage-menubar?color=2f6fde)](https://github.com/baldwinsung/storage-menubar/releases/latest)
[![Build](https://github.com/baldwinsung/storage-menubar/actions/workflows/build.yml/badge.svg)](https://github.com/baldwinsung/storage-menubar/actions/workflows/build.yml)
![macOS 13+](https://img.shields.io/badge/macOS-13%2B-000000?logo=apple)
![Universal](https://img.shields.io/badge/universal-Apple%20silicon%20%2B%20Intel-555555)
[![MIT](https://img.shields.io/badge/license-MIT-32d74b)](LICENSE)

<img src="screenshots/states.svg" width="920" alt="Green drive under 80%, yellow from 80%, red from 90%, flashing red siren from 95%">

</div>

A tiny native macOS app that shows how full your internal disk is, as a
percentage, and gets louder as space runs out.

| Disk used | Menu bar shows |
|---|---|
| under 80% | 🟢 green drive |
| 80% and over | 🟡 yellow drive |
| 90% and over | 🔴 red drive |
| 95% and over | 🚨 flashing red siren |

<div align="center">
<img src="screenshots/storage-menubar.png" width="460" alt="Mock-up of the menu: used and free space, Copy Summary, Open Storage Settings (made-up values)">
</div>

The menu gives used, total and free space and opens Storage settings.
**Help → Copy Summary** (⌘C) puts a few lines on the clipboard: app and macOS version,
percentage, used, total, free and purgeable space. No computer or user name.
Free space counts purgeable space, as Finder does. It refreshes every minute.

> ⚠️ **Disclaimer:** This software is provided "as is", without warranty of any kind. The author(s) are not liable for any damages or issues arising from the use of this software. Use at your own risk. See [LICENSE](LICENSE) for full details.

> 🤖 **AI Disclosure:** This project was created with assistance from [Claude](https://claude.ai) by Anthropic.

## Install / upgrade

```bash
curl -fsSL https://raw.githubusercontent.com/baldwinsung/storage-menubar/main/install.sh | bash
```

Downloads the latest [release](https://github.com/baldwinsung/storage-menubar/releases),
checks its SHA-256, installs to `/Applications`, adds it to Open at Login and
opens it. Requires macOS 13 or later.

From source (needs `xcode-select --install`):
`git clone https://github.com/baldwinsung/storage-menubar.git && cd storage-menubar && ./build.sh`

### Options

The installer adds the app to **Open at Login**; turn it off any time in the
app's menu. Updates from the app's menu keep your choice. To install without
changing Open at Login:

```bash
curl -fsSL https://raw.githubusercontent.com/baldwinsung/storage-menubar/main/install.sh | bash -s -- --no-login
```

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/baldwinsung/storage-menubar/main/uninstall.sh | bash
```

Quits StorageMenuBar, takes it out of Open at Login and removes it.
Your settings are kept. Add options after `bash -s --`:

| Option | What it does |
|---|---|
| `--purge` | also removes its settings, caches and permissions |
| `--dry-run` | shows what would be removed, changes nothing |

## See the other states

Quit the app, then preview any percentage:

```bash
open -a StorageMenuBar --args --percent 97
```
