# Fire TV, Unbloated

An ad-free, Apple TV-style home screen for Amazon Fire TV, plus a debloat that turns off
Amazon's ads, viewing tracking and shopping junk. **No root, no jailbreak, and nothing that
signs you out of your apps.** Every change is reversible.

| Before | After |
|---|---|
| ![before](docs/screenshots/before.jpg) | ![after](docs/screenshots/after_home.jpg) |

One-page overview: `docs/Fire-TV-Unbloated.pdf`. Security notes: `docs/SECURITY-AUDIT.md`.

## Easiest way: let your AI assistant do it
1. Unzip this folder.
2. Open it in **Claude Code** (or any coding agent that can run terminal commands):
   `cd fire-tv-unbloated && claude`
3. Say: **"Set up my Fire TV with this kit."**

It follows `CLAUDE.md`: walks you through turning on ADB, asks before every change, asks how
you want your apps ordered, and never does anything that could sign you out.

## Doing it yourself
Needs `adb` (Mac: `brew install android-platform-tools`) and the TV on the same Wi-Fi.

1. On the TV: Settings → My Fire TV → About → click the device name 7 times. Then
   Developer Options → ADB debugging ON. Note the IP under About → Network.
2. `adb connect <tv-ip>:5555`, then accept the prompt on the TV.
3. Look before changing anything: `scripts/check.sh <tv-ip>`
4. Edit `packages.txt` (comment out anything you want to keep), then `scripts/debloat.sh <tv-ip>`
5. Edit `home.conf` (your app order), then `scripts/install-home.sh <tv-ip>`
   (add `--prebuilt` if you don't have JDK 17 + Android SDK to build it)
6. Optional: `scripts/dns.sh <tv-ip> on` (ad-blocking DNS) and `scripts/block-updates.sh <tv-ip>`

| Script | What it does |
|---|---|
| `scripts/check.sh` | Read-only status. Changes nothing. |
| `scripts/debloat.sh` | Disables the packages in `packages.txt` (never uninstalls). |
| `scripts/install-home.sh` | Installs the home screen and gives it the Home button. |
| `scripts/dns.sh on\|off` | AdGuard ad-blocking DNS for the whole TV. |
| `scripts/block-updates.sh [--undo]` | Stops Fire OS background auto-updates. |
| `scripts/reapply.sh` | Puts it all back after an update. Safe to run any time. |
| `scripts/undo.sh` | Back to stock: packages on, Amazon home, updates and DNS back. |

## How it works
- **Debloat:** `pm disable-user` over ADB. Apps stay installed; `pm enable` turns them back on.
- **Home screen:** a modified [dumbtv home](https://github.com/humblemuzzu/dumbtv) (MIT), in
  `launcher/`. About 1,750 lines of plain Java, 45 KB, **zero permissions and no internet**.
  Fire OS won't let you change launchers, so a small accessibility service notices Amazon's
  home screen and swaps this one in. It can't read what's on screen.
- **Survives reboots:** tested by pulling the power cord. Everything came back by itself.

Tested on a Fire TV 55" 4-Series (AFTTI43), Fire OS 7.7. Other Fire TVs likely work, untested.
Use at your own risk.
