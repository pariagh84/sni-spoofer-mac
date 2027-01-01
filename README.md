<p align="center"><img src="docs/icon.png" width="128" alt="SNI Spoofer icon"></p>
<h1 align="center">SNI Spoofer</h1>
<p align="center">SNI spoofing with a real window. For Mac, Windows and Linux.</p>
<p align="center"><img src="docs/off.png" width="250" alt="SNI Spoofer: before connecting"> <img src="docs/on.png" width="250" alt="SNI Spoofer: connected"> <img src="docs/share.png" width="250" alt="SNI Spoofer: sharing with phones"></p>

A filter often decides by the site name at the start of a connection. SNI Spoofer first sends a decoy that names an allowed site, which the real server ignores, and then connects to **your own server**. It does what command-line SNI spoofing tools do, with a window and without a terminal.

It is free and open source, and it has no ads, accounts or analytics.

## What it does

- **Takes your server link.** Paste a `vless://`, `vmess://` or `trojan://` link that uses TLS, usually one behind Cloudflare.
- **Finds a site name that works.** It tests a list of allowed sites on your network, and you can add your own.
- **Finds an edge address that works.** Give it a list of CDN addresses, and it uses the ones that answer.
- **Shows both sides:** what the filter sees, and what you reach.
- **Covers the whole device.** Every app goes through the connection, not only the browser. If the connection drops, traffic waits instead of leaking out.
- **Tests the connection.** See the ping, the download speed, and whether YouTube, Instagram and Telegram open.
- **Shares with phones.** Other phones can use the connection, including the iPhone that gives your computer its hotspot. Scan a code, or type in a proxy address.
- **Cleans up after itself.** Your network settings are put back when you disconnect or quit, and after a crash.

## Install

| System | Download | Then |
|---|---|---|
| **Windows** 10 or later | [`sni-spoofer-1.2-windows-amd64-setup.exe`](https://github.com/pariagh84/sni-spoofer-mac/releases/download/v1.2/sni-spoofer-1.2-windows-amd64-setup.exe) | Open it. If SmartScreen appears, choose **More info > Run anyway** |
| **Mac** with Apple silicon, macOS 13 or later | [`SNI-Spoofer-1.2-arm64.dmg`](https://github.com/pariagh84/sni-spoofer-mac/releases/download/v1.2/SNI-Spoofer-1.2-arm64.dmg) | Drag **SNI Spoofer** into **Applications** and open it. Then allow it in **System Settings > Privacy & Security > Open Anyway** |
| **Linux** (Ubuntu 22.04, Debian 12 or later) | [`sni-spoofer_1.2_amd64.deb`](https://github.com/pariagh84/sni-spoofer-mac/releases/download/v1.2/sni-spoofer_1.2_amd64.deb) or [`sni-spoofer_1.2_arm64.deb`](https://github.com/pariagh84/sni-spoofer-mac/releases/download/v1.2/sni-spoofer_1.2_arm64.deb) | `sudo apt install ./sni-spoofer_1.2_amd64.deb` |

The warnings appear because the apps are not registered with Microsoft or Apple, which costs money every year. You only see them once. A portable `.zip` for Windows, a `.tar.gz` for other Linux systems and the SHA-256 sums are on the [release page](https://github.com/pariagh84/sni-spoofer-mac/releases/latest).

<p align="center"><img src="docs/windows.png" height="420" alt="SNI Spoofer on Windows"></p>

## Before you rely on it

- **You need your own server.** The app does not come with any.
- **Not yet tested with a real filtered server.** The parts are tested, the whole path is not. Whether the decoy works also depends on your network's filter.
- **Not for Android or Windows on ARM.** Android does not let an app send decoys without root, and the driver it needs on Windows only exists for x64.
- **Some antivirus apps warn about WinDivert**, the driver that sends the decoys on Windows.
- **Your computer asks for permission.** Covering every app needs administrator rights, so Windows, macOS or Linux asks when you connect.
- **What has been tested.** The Windows (x64) and Linux versions were tested on GitHub's machines, and the Mac version on a real Mac. Sharing with real phones has not been tested yet. If something does not work, please open an issue.

## Build from source

Every push builds the Windows and Linux versions on GitHub, in [`build.yml`](.github/workflows/build.yml). For the Mac version you need [Go](https://go.dev/dl/), [Rust](https://rustup.rs) and the Xcode command line tools.

```bash
git clone https://github.com/pariagh84/sni-spoofer-mac.git
cd sni-spoofer-mac
bash packaging/cores.sh cores
CORES="$PWD/cores" bash packaging/build.sh SNISpoofer
```

The installer is then in `build/`. Run the tests with `cd engine && go test ./...`.

| Folder | What it does |
|---|---|
| `engine` | The networking, in Go. Several apps share it, so it can do more than this app uses |
| `apps/SNISpoofer`, `apps/Kit` | The Mac app, in Swift |
| `ui` | The window on other systems |
| `shell` | The Windows and Linux apps around it |
| `packaging`, `ci` | Draw the icons, make the installers, and test them |

More apps: [Kabootar](https://github.com/pariagh84/kabootar) finds Telegram proxies and covers the whole device, [MahsaNG](https://github.com/pariagh84/mahsang-desktop-mac) finds free servers, and [NPVT Opener](https://github.com/pariagh84/npvt-opener) opens `.npvt` files.

## License and credits

[GPL-3.0](LICENSE). This app builds on the work of others, listed in [NOTICES](packaging/licenses/NOTICES.txt).
