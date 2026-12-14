# 💽 StorageMenuBar

A tiny native macOS menu bar app that shows how full your Mac's internal disk
is, as a percentage.

| Disk used | Menu bar shows |
|---|---|
| under 80% | 🟢 green drive |
| 80% and over | 🟡 yellow drive |
| 90% and over | 🔴 red drive |
| 95% and over | 🚨 flashing red siren |

The menu gives used, total and free space, and opens Storage settings.
Free space counts purgeable space, as Finder does. It refreshes every minute.

> ⚠️ **Disclaimer:** This software is provided "as is", without warranty of any kind. The author(s) are not liable for any damages or issues arising from the use of this software. Use at your own risk. See [LICENSE](LICENSE) for full details.

> 🤖 **AI Disclosure:** This project was created with assistance from [Claude](https://claude.ai) by Anthropic.

## Install / upgrade

```bash
curl -fsSL https://raw.githubusercontent.com/baldwinsung/storage-menubar/main/install.sh | bash
```

Downloads the latest [release](https://github.com/baldwinsung/storage-menubar/releases),
checks its SHA-256, installs to `/Applications` and opens it. Turn on
**Preferences → Open at Login** to keep it there. Requires macOS 13 or later.

From source (needs `xcode-select --install`):
`git clone https://github.com/baldwinsung/storage-menubar.git && cd storage-menubar && ./build.sh`

## See the other states

Quit the app, then preview any percentage:

```bash
open -a StorageMenuBar --args --percent 97
```
