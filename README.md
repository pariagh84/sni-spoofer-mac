<p align="center"><img src="docs/icon.png" width="128" alt="SNI Spoofer icon"></p>
<h1 align="center">SNI Spoofer for Mac</h1>
<p align="center"><img src="docs/off.png" width="250" alt="SNI Spoofer: the window before connecting"> <img src="docs/on.png" width="250" alt="SNI Spoofer: connected"> <img src="docs/share.png" width="250" alt="SNI Spoofer: sharing with iPhones"></p>

A filter often decides by the site name at the start of a connection. SNI Spoofer first sends a decoy that names an allowed site, which the real server ignores, and then connects to **your own server**. It does for the Mac what command-line SNI spoofing tools do, with a window and without Terminal.

It is free and open source, and it has no ads, accounts or analytics.

## What it does

- **Takes your server link.** Paste a `vless://`, `vmess://` or `trojan://` link that uses TLS, usually one behind Cloudflare.
- **Shows both sides:** what the filter sees, and what you reach.
- **Covers the whole Mac.** Every app goes through the connection, including games and Terminal. If the connection drops, traffic waits instead of leaking out.
- **Shares with iPhones.** Other phones can use the connection, including the iPhone that gives this Mac its hotspot. Scan a code, or type in a proxy address.
- **Cleans up after itself.** Your network settings are put back when you disconnect or quit, and after a crash.

## Install

You need a Mac with Apple silicon (M1 or later) and macOS 13 or later.

1. Download the `.dmg` file from the [latest release](https://github.com/pariagh84/sni-spoofer-mac/releases/latest).
2. Open it and drag **SNI Spoofer** into **Applications**.
3. Open the app. macOS will block it the first time, because it is not notarized by Apple.
4. Go to **System Settings > Privacy & Security**, scroll down, and click **Open Anyway**. You only do this once.

## Before you rely on it

- **You need your own server.** The app does not come with any.
- **Not yet tested with a real filtered server.** The parts are tested, the whole path is not. Whether the decoy works also depends on your network's filter.
- **macOS asks for your password.** Sending decoys and covering every app need administrator rights, so macOS asks once each time you open the app.
- **Sharing is tested between programs on a Mac, not yet with real iPhones.** If a phone does not connect, please open an issue.

## Build from source

You need [Go](https://go.dev/dl/), [Rust](https://rustup.rs) and the Xcode command line tools.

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
| `apps/SNISpoofer` | This app's window, in SwiftUI |
| `apps/Kit` | The parts of the window that the apps share |
| `packaging` | Draws the icon and makes the installer |

More Mac apps: [MahsaNG](https://github.com/pariagh84/mahsang-desktop-mac) finds free servers, and [NPVT Opener](https://github.com/pariagh84/npvt-opener) opens `.npvt` files.

## License and credits

[GPL-3.0](LICENSE). This app builds on the work of others, listed in [NOTICES](packaging/licenses/NOTICES.txt).
