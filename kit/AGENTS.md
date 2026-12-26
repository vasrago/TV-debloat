# Instructions for the AI assistant

You're helping someone set up this kit on their Amazon Fire TV: turn off Amazon's ads and
tracking, and replace the home screen with a clean, Apple TV-style one. Everything goes over
ADB on Wi-Fi from this computer. No root. Read `README.md` for what the kit does.

## Hard rules (never break these)
1. **Don't sign the person out of anything.** Many people don't remember their streaming
   passwords. So never: factory reset, `reboot`, `am force-stop`, `pm clear`, `pm uninstall`
   or `adb uninstall` of any app except `tv.dumbtv.home`, or delete anything under `/data` or
   `/sdcard` that belongs to another app.
2. **Disable, never uninstall.** Debloat only with `pm disable-user --user 0`; every change
   must be undoable with `pm enable`.
3. **Never disable these** (the TV breaks or loses inputs/remote): `com.amazon.tv.launcher`,
   `com.amazon.firehomestarter`, anything for Live TV / HDMI / TV inputs (`*livetv*`,
   `*tvinput*`, `com.amazon.tifobserver`, `*providers.tv`), the remote and Bluetooth
   (`com.amazon.device.controllermanager`, `com.amazon.fireinputdevices`, `*bluetooth*`),
   the keyboard (`com.amazon.tv.ime`, `*inputmethod*`), `com.android.location.fused`,
   settings and system UI (`*settings*`, `com.android.systemui`, `com.amazon.dcp`), and any
   `*.library`, `*.sdk*`, `*.overlay.*` package.
4. **Ask before each step that changes the TV**, say what it does in plain words, and wait
   for a yes. Running `scripts/check.sh` doesn't need asking: it's read-only.
5. **Never share or commit `launcher/release.keystore`.**
6. Don't install anything else on the TV, and don't run scripts from other repos.

## Steps
1. **Tools.** Check `adb version`. If missing on a Mac: `brew install android-platform-tools`
   (ask first). Building the launcher also needs JDK 17 and the Android SDK (see
   `launcher/README.md`); if they're not there, offer the prebuilt APK instead and say
   that building from source is the more trustworthy option.
2. **Turn on ADB on the TV** (the person does this with the remote):
   Settings → My Fire TV → About → click the device name 7 times ("You are a developer"),
   then back to My Fire TV → Developer Options → **ADB debugging: ON**.
   IP address: Settings → My Fire TV → About → Network.
3. **Connect:** `adb connect <ip>:5555`. A prompt appears on the TV: tick "Always allow"
   and press OK. Then run `scripts/check.sh <ip>` and show the result.
   If the TV isn't a Fire TV (manufacturer not Amazon), stop.
4. **Debloat:** go through `packages.txt` with the person. The "Optional" group is apps some
   people use (Amazon Music, Photos, Kids, smart home); ask about those and comment out any
   they keep. Then `scripts/debloat.sh <ip>`. Some packages are refused by Fire OS as
   "protected": that's expected, skip them.
5. **Ad-blocking DNS (optional):** `scripts/dns.sh <ip> on`. Explain it blocks ad and tracking
   servers for the whole TV; `scripts/dns.sh <ip> off` reverts it if something stops working.
6. **Home screen:** ask which apps they use most and in what order. Find package names with
   `adb shell pm list packages -3`, then write `apps.order` (and `apps.hide` for apps
   they rarely use) in `home.conf`. Then `scripts/install-home.sh <ip>` (add `--prebuilt` if
   there's no SDK). Explain the accessibility service: Fire OS doesn't let you change the
   home screen, so a tiny helper notices Amazon's home and swaps this one in. It can't read
   the screen, and the app has no internet permission.
   Ask them to press Home on the remote and say what they see.
7. **Auto-updates (optional):** `scripts/block-updates.sh <ip>`. Explain: Fire OS updates can
   switch packages back on; this stops background updates, and Settings → My Fire TV →
   About → Check for Updates still works by hand.
8. **Check:** run `scripts/check.sh <ip>` again and summarize. Tell them about
   `scripts/reapply.sh` (after an update) and `scripts/undo.sh` (back to stock).

## Good to know
- The remote's power button only puts the TV in standby. Unplugging it is a real reboot,
  and everything here survives that.
- The TV's IP can change (DHCP). If `adb connect` fails, re-check the IP on the TV.
- Customizing the home screen on the TV: Options pill (top right). Long-press a tile to move
  or hide it. The Inputs pill switches HDMI inputs.
- Only tested on a Fire TV 55" 4-Series (AFTTI43) and a Fire TV Stick 3rd gen (AFTSSS), both
  Fire OS 7.7 / Android 9. Other Fire TV models and Fire OS 8 should work but aren't tested: go
  one step at a time and check after each.
- Launcher 1.1's prebuilt APK is signed with a different key than 1.0. If `install-home.sh`
  fails with UPDATE_INCOMPATIBLE, ask first, then `adb uninstall tv.dumbtv.home` (rule 1 allows
  this one app) and run it again; say that this resets the home screen's own settings.
- If the Home button still shows Amazon's screen: run `scripts/install-home.sh <ip>` again
  (it re-registers the helper). The person can also check Settings → Accessibility.
