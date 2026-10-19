# Fire TV Debloat Log

- **Date:** 2026-09-02
- **Device:** Amazon Fire TV 55" 4-series (AFTTI43 "brandenburg"), Fire OS 7.0 (Android 9, SDK 28)
- **Method:** `pm disable-user --user 0` only. Nothing uninstalled. Every change is reversible with `adb shell pm enable <package>`.

## Baseline (before)
- Total RAM: 1,703,156K — Free RAM: 579,412K — Used RAM: 1,285,179K
- 284 packages total, 259 system, 2 already disabled before we started
  (`com.android.nfc`, `com.amazon.comms.starktachyon` — left untouched)
- Raw captures: `before-meminfo.txt`, `before-packages-all.txt`,
  `before-packages-system.txt`, `before-packages-disabled.txt`

## Protected list (Fire TV equivalents of the user's TCL list — never disable)
- `com.amazon.tv.launcher` — home screen (no alternative launcher installed)
- `com.amazon.firehomestarter` — home button handler
- `com.amazon.tv.livetv`, `com.amazon.franktvinput`, `com.amazon.mediatek.livetv`,
  `com.mediatek.tvinput`, `com.mediatek.tvinputservice.arbitratorservice`,
  `com.amazon.tifobserver`, `com.amazon.tv.inputpreference.service`,
  `com.amazon.tv.channelscan`, `com.amazon.providers.tv`, `com.android.providers.tv`
  — HDMI / antenna / TV input stack
- `com.amazon.device.controllermanager`* / `com.amazon.autopairservice`,
  `com.amazon.fireinputdevices`, `com.amazon.device.bluetoothpa`,
  `com.amazon.device.bluetoothkeymaplib`, `com.android.bluetooth` — remote control & pairing
- `com.amazon.tv.ime`, anything matching `*.inputmethod.*` — on-screen keyboard
- `com.android.location.fused` — boot-loop risk per user's rule
- `com.amazon.dcp`, `com.amazon.device.settings`, `com.amazon.tv.settings.*`,
  `com.android.settings`, `com.android.systemui`, `com.amazon.tv.quicksettings*`,
  `com.amazon.tv.routing`, `com.amazon.tv.keypolicymanager` — core system/settings
- All `*.library`, `*.sdk*`, `*.api`, `*.resources`, `*.overlay.*` packages — shared
  libraries/overlays other apps link against

## Actions

### Batch 1 — ads/recommendations/telemetry (2026-09-02)
Command used per package: `adb shell pm disable-user --user 0 <package>`
Undo per package: `adb shell pm enable <package>`

Disabled:
- `com.amazon.sneakpeek` — autoplaying home-screen video previews/ads
- `com.amazon.media.recommendations` — "recommended for you" engine
- `com.amazon.tv.acr` — automatic content recognition (viewing tracking)
- `com.amazon.dp.logger` — Amazon logging service
- `com.amazon.wirelessmetrics.service` — Wi-Fi telemetry
- `com.amazon.neo.minerva` — Minerva metrics uploader
- `com.amazon.neo.minerva.logcat` — Minerva log collector

Refused by Fire OS ("Cannot disable a protected package" — not possible without root, skipped):
- `com.amazon.ftvads.deeplinking`
- `com.amazon.device.crashmanager`
- `com.amazon.device.logmanager`

### Batch 2 — shopping/demos/tutorials (2026-09-02)
User tested after Batch 1: inputs, Netflix, YouTube, sound, keyboard all OK.
Disabled (undo: `adb shell pm enable <package>`):
- `com.amazon.shoptv.client` — Amazon Shopping on TV
- `com.amazon.shoptv.firetv.client` — shopping integration on home screen
- `com.amazon.kso.blackbird` — sponsored/shopping content integration
- `com.amazon.minitv.android.app` — Amazon MiniTV ad-supported streaming
- `com.amazon.hedwig` — built-in help/support videos
- `com.amazon.tmm.tutorial` — remote tutorial
- `com.amazon.storm.lightning.tutorial` — Fire TV app tutorial
- `com.amazon.tv.democontent.provider` — retail demo content
- `com.amazon.tv.releasenotes` — post-update "what's new" screens
- `com.amazon.tv.fw.metrics` — framework usage metrics

### Batch 3 — Music/Photos/Kids/smart-home (2026-09-02)
User tested after Batch 2: all OK. User also turned off Featured Content
video/audio autoplay and the three Privacy Settings toggles in the TV's settings UI.
Disabled (undo: `adb shell pm enable <package>`):
- `com.amazon.bueller.music` — Amazon Music app
- `com.amazon.bueller.photos` — Amazon Photos app / photo screensaver source
- `com.amazon.tahoe` — Amazon Kids (kids profiles)
- `com.amazon.tv.matter` — Matter smart-home hub service
- `com.amazon.tv.mattercohost` — Matter co-host service
- `com.amazon.whisperjoin.middleware.np` — Echo device easy-setup helper
- `com.amazon.net.smartconnect` — Wi-Fi simple setup for Amazon devices
- `com.amazon.wifilocker` — Wi-Fi password sharing with Amazon

### Final steps (2026-09-02)
- Animation scales halved: `settings put global window_animation_scale 0.5`,
  `transition_animation_scale 0.5`, `animator_duration_scale 0.5`
  (undo: set all three back to `1`)
- Caches trimmed: `pm trim-caches 999999999999`
- Ad-blocking DNS enabled: `settings put global private_dns_mode hostname`,
  `settings put global private_dns_specifier dns.adguard-dns.com`
  (previous state: both `null`; fallback: `restore-dns.sh`)
- TV rebooted; DNS validated after reboot, animations persisted.
- User turned off Featured Content autoplay + 3 privacy toggles in TV settings UI.

### Results (settled idle, ~7 min after reboot)
- Used RAM: 1,285,179K -> 1,219,571K (about 66 MB less)
- App memory in use (used pss): 1,010,827K -> 922,603K (about 88 MB less)
- Caveat: the "before" reading was taken with Hulu/Apple TV/Spotify resident after
  7h uptime, so numbers are indicative, not lab-grade.
- 27 packages now disabled (25 from this session + 2 pre-existing).
- Full undo: `undo-everything.sh` in this folder.

### FLauncher experiment (2026-09-02) — REVERTED
Sideloaded FLauncher 0.18.0 (official GitLab release, `me.efesser.flauncher`) via
`adb install`. User tried it and didn't like it; uninstalled the same day with
`adb uninstall me.efesser.flauncher`. The Amazon launcher and home button were
never modified during the experiment. No other changes made or reverted.

User decisions from Q&A: Alexa/voice stays ENABLED (uses mic button); AirPlay and
casting stay ENABLED; Amazon Music/Photos, Amazon Kids, and smart-home/Matter/Echo-setup
packages approved for a later batch. NBC Sports and Tennis TV unused but kept per user.

## Reskin (2026-10-18) — in progress
Rule from the user: never reboot/reset, force-stop or clear app data (forgotten passwords).
- Installed Projectivy Launcher 4.72 (official GitHub release, signer verified, see reskin/SECURITY-AUDIT.md).
  Declined notification access and usage/crash reports in onboarding.
- Enabled its accessibility service: `settings put secure enabled_accessibility_services com.spocky.projengmenu/com.spocky.projengmenu.services.ProjectivyAccessibilityService`
  and `accessibility_enabled 1` (previous value of both: null / unset).
  Undo: `adb shell settings put secure enabled_accessibility_services '""'` then `adb uninstall com.spocky.projengmenu`.
- Pushed wallpaper to /sdcard/Pictures/central-park-winter-4k.jpg (also in reskin/).
  Photo: "Central Park" by Rodrigo Paredes, CC BY 2.0, Wikimedia Commons.
- Finding: a custom wallpaper file in Projectivy needs Premium. Evaluating dumbtv home
  (github.com/humblemuzzu/dumbtv, launcher only) as a free, open-source alternative.
- Projectivy REMOVED same day (paywalled wallpaper, closed source): accessibility service
  cleared (`enabled_accessibility_services` = "", `accessibility_enabled` 0), then
  `adb uninstall com.spocky.projengmenu`. Home is back on Amazon's launcher.
- Chosen replacement: dumbtv home, built from source at commit 38bc6d2 (source reviewed:
  no permissions, no network, accessibility service sees window changes only).
- dumbtv home INSTALLED (self-built from source, own signing key in
  reskin/dumbtv-src/launcher/release.keystore — keep it, updates need the same key).
  Local edits to Home.java: apps row pushed to the bottom, "APPS" heading hidden.
  Settings changed (previous values: both unset/null):
    `settings put global alarm_manager_constants min_futurity=0`
    `settings put secure enabled_accessibility_services tv.dumbtv.home/tv.dumbtv.home.Guard`
    `settings put secure accessibility_enabled 1`
    `dumpsys deviceidle whitelist +tv.dumbtv.home`, `cmd package set-home-activity tv.dumbtv.home/.Home`
  Config: reskin/home.conf (copy of /sdcard/Android/data/tv.dumbtv.home/files/home.conf):
  graphite background, white focus, medium tiles, labels on focus. Wallpaper tried and removed.
  Home button verified: Settings -> HOME lands on dumbtv home.
  Undo: reskin/undo-launcher.sh
- More launcher edits (same day): Inputs pill next to Options/Settings opens an HDMI list
  (inputs row turned off in home.conf), pills moved in from the right edge (TV overscan),
  bigger clock (76) and date (22), banners scaled without distortion (YouTube TV was stretched).
  App order: YouTube TV, Netflix, Max, Hulu, Paramount+, Disney+, then the rest.
- More launcher edits: tiles sized so exactly 5 fit and the row scrolls by whole tiles
  (no cut-off cards); faint chevrons show when apps are off-screen; Settings pill no longer
  clipped when highlighted (was the 6% focus zoom, not overscan); "Other Apps" tile at the
  end of the row opens a full-page grid (new Drawer screen) of every hidden app.
  Hidden from the row (still installed, logins kept): Plex, ESPN, Fubo, The Chosen,
  AirPlay, FireMirror, plus Amazon Music, Luna, Silk, Troubleshooting.
- Pressing past either end of the row no longer scrolls into a half-tile position.
- Launcher source now lives in reskin/launcher/ (MIT, from github.com/humblemuzzu/dumbtv
  commit 38bc6d2, with the edits above). Build: `reskin/launcher/build.sh`, install:
  `adb install -r reskin/launcher/build/dumbtv-home.apk`. The signing key
  reskin/launcher/release.keystore is NOT in git — back it up; updates need the same key.

### Automatic Fire OS updates (2026-10-18)
Fire OS 7.7.1.7. Without root, the real updater can't be disabled (Amazon protects it), so:
- `pm disable-user --user 0 com.amazon.tv.forcedotaupdater.v2` (forced-update helper)
- `appops set <pkg> RUN_ANY_IN_BACKGROUND ignore` and `RUN_IN_BACKGROUND ignore` for
  com.amazon.device.software.ota and com.amazon.device.software.ota.override
  (previous: allow). It can no longer run in the background to fetch/install updates;
  Settings → My Fire TV → About → Check for Updates still works by hand.
Undo: reskin/undo-update-block.sh
- Inputs pill now opens a dark rounded dropdown styled like the pills (was a stock Android dialog).
- Found re-enabled on 2026-10-18 (not by us; likely an Appstore update): com.amazon.bueller.music,
  com.amazon.hedwig, com.amazon.tahoe. Disabled again with the user's OK (same undo: pm enable).
  If they keep coming back, run the September list again: `while read p; do adb shell pm disable-user --user 0 "$p"; done < kapatilanlar.txt`

### Power-cut test (2026-10-18) — PASSED
Mains unplugged ~60 s (uptime reset from 13.6 days to 66 s). After boot: dumbtv home in front,
Home-button service bound, alarm constant kept, 28 packages disabled, OTA background block
kept, AdGuard DNS kept, animations 0.5. Note: the remote's power button is only standby on
this TV; it never reboots it.
- Left/right on the pills now stays on the pills (Inputs used to jump down into the app row).
