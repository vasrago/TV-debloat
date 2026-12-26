<h1 align="center">Fire TV, Unbloated</h1>

<p align="center">
  <b>An ad-free, Apple TV-style home screen for Amazon Fire TV,<br>
  plus a debloat that turns off Amazon's ads, viewing tracking and shopping junk.</b>
</p>

<p align="center">
  No root &nbsp;·&nbsp; No jailbreak &nbsp;·&nbsp; Nothing that signs you out &nbsp;·&nbsp; Every change is reversible
</p>

<table>
  <tr>
    <th width="50%">Before</th>
    <th width="50%">After</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/before.jpg" alt="Amazon's stock Fire TV home screen"></td>
    <td><img src="docs/screenshots/after_home.jpg" alt="The replacement home screen: a clock and one row of apps"></td>
  </tr>
</table>

## What you get

| | |
|---|---|
| 🧹 **Debloat** | Turns off Amazon's ad, recommendation, tracking, telemetry, shopping and tutorial packages. They are disabled, never uninstalled. |
| 🏠 **Home screen** | A clock and one row of your apps, in your order. 45 KB, zero permissions, no internet access. |
| 🔁 **Reversible** | One script puts everything back to stock. |
| 🔐 **Stays signed in** | Nothing is force-stopped, cleared, reset or rebooted, so your streaming apps keep their logins. |
| 🛡️ **Optional extras** | Ad-blocking DNS for the whole TV, and a block on Fire OS background auto-updates. |

<table>
  <tr>
    <td width="33%"><img src="docs/screenshots/row_end.jpg" alt="The end of the app row"></td>
    <td width="33%"><img src="docs/screenshots/drawer.jpg" alt="The Other Apps page"></td>
    <td width="33%"><img src="docs/screenshots/inputs.jpg" alt="The Inputs dropdown"></td>
  </tr>
  <tr>
    <td align="center"><sub>The row scrolls a whole tile at a time</sub></td>
    <td align="center"><sub>Rarely used apps live under Other Apps</sub></td>
    <td align="center"><sub>HDMI inputs, on TVs that have them</sub></td>
  </tr>
</table>

One-page overview: [`docs/Fire-TV-Unbloated.pdf`](docs/Fire-TV-Unbloated.pdf) ·
Security notes: [`docs/SECURITY-AUDIT.md`](docs/SECURITY-AUDIT.md)

## Quick start

### Easiest: let your AI assistant do it

1. Unzip this folder.
2. Open it in **Claude Code**, or any coding agent that can run terminal commands:
   ```sh
   cd fire-tv-unbloated && claude
   ```
3. Say: **"Set up my Fire TV with this kit."**

It follows [`CLAUDE.md`](CLAUDE.md): it walks you through turning on ADB, asks before every
change, asks how you want your apps ordered, and never does anything that could sign you out.

### Or do it yourself

You need `adb` (Mac: `brew install android-platform-tools`) and the TV on the same Wi-Fi.

1. **Turn on ADB on the TV.** Settings → My Fire TV → About → click the device name 7 times.
   Then Developer Options → ADB debugging ON. Note the IP under About → Network.
2. **Connect**, then accept the prompt on the TV:
   ```sh
   adb connect <tv-ip>:5555
   ```
3. **Look before changing anything.** This is read-only:
   ```sh
   scripts/check.sh <tv-ip>
   ```
4. **Debloat.** Edit `packages.txt` first and comment out anything you want to keep:
   ```sh
   scripts/debloat.sh <tv-ip>
   ```
5. **Install the home screen.** Edit `home.conf` first to set your app order:
   ```sh
   scripts/install-home.sh <tv-ip> --prebuilt
   ```
   Drop `--prebuilt` to build the launcher from source (needs JDK 17 and the Android SDK).
6. **Optional extras:**
   ```sh
   scripts/dns.sh <tv-ip> on        # ad-blocking DNS
   scripts/block-updates.sh <tv-ip> # stop background auto-updates
   ```

## Scripts

| Script | What it does |
|---|---|
| `scripts/check.sh` | Read-only status. Changes nothing. |
| `scripts/debloat.sh` | Disables the packages in `packages.txt`. Never uninstalls. |
| `scripts/install-home.sh` | Installs the home screen and gives it the Home button. |
| `scripts/dns.sh on\|off` | AdGuard ad-blocking DNS for the whole TV. |
| `scripts/block-updates.sh [--undo]` | Stops Fire OS background auto-updates. |
| `scripts/reapply.sh` | Puts it all back after an update. Safe to run any time. |
| `scripts/undo.sh` | Back to stock: packages on, Amazon home, updates and DNS back. |

## How it works

- **Debloat.** `pm disable-user` over ADB. Apps stay installed, and `pm enable` turns them back on.
- **Home screen.** A modified [dumbtv home](https://github.com/humblemuzzu/dumbtv) (MIT), in
  [`launcher/`](launcher/). About 1,900 lines of plain Java, 45 KB, **zero permissions and no
  internet**.
- **Home button.** Fire OS won't let you change launchers, so a small accessibility service
  notices Amazon's home screen and swaps this one in. It can't read what's on screen. It keeps
  trying until this home screen is actually in front.
- **Reboots.** Tested on the TV by pulling the power cord: everything came back by itself.

## Good to know

- **Blocking auto-updates is a trade-off.** It stops an update from undoing the debloat, but
  the TV also stops getting security patches until you run Settings → My Fire TV → About →
  Check for Updates yourself.
- **The DNS option sends the TV's lookups to AdGuard.** `scripts/dns.sh <tv-ip> off` reverts it.
- **Updating from launcher 1.0.** The 1.1 prebuilt APK is signed with a new key, so Android
  refuses to install it over 1.0. Remove the old one first with `adb uninstall tv.dumbtv.home`
  (this touches no other app, but resets the home screen's own settings), then run
  `scripts/install-home.sh` again.
- **A TV set that should power on to an HDMI input.** Set `boot=leave` in `home.conf`, or the
  home screen takes over after a power-on.

## Tested on

| Device | Model | Fire OS |
|---|---|---|
| Fire TV 55" 4-Series | AFTTI43 | 7.7 |
| Fire TV Stick (3rd gen) | AFTSSS | 7.7.1.8 |

Other Fire OS devices likely work but are untested. Devices on Amazon's newer Vega OS are not
Android and will not work. Use at your own risk.

## What's new in 1.1

- The Home-button swap is now checked and retried, instead of fired once and assumed to work.
- A stray dialog, toast or screensaver window can no longer cancel the swap.
- After a power-on the home screen takes over even if Amazon's got there first.
- A quick second press of Home is no longer ignored.
