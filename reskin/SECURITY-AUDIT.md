# Reskin security audit — 2026-10-18

## Root
- The TV is **not rooted**: no `su` binary in /system/bin, /system/xbin or /sbin; ADB runs as
  uid 2000 (shell). Projectivy's "root check" just looks for `su`, finds none, and moves on.
  Nothing on this TV can grant root to any app.

## Projectivy Launcher 4.72 (com.spocky.projengmenu)
- Source: developer's official GitHub releases (github.com/spocky/miproja1). Closed source;
  the repo only hosts APKs.
- Signer: CN=Despesse Mickael, Villeurbanne FR,
  SHA-256 F6:69:7B:F4:08:2E:E9:75:11:E4:DE:07:86:31:93:88:4A:01:5B:7A:B5:86:04:30:32:1B:DA:10:42:B0:AA:DD.
  Same key as the independent APKPure copy (cross-check).
- Declined in onboarding: notification access, anonymous usage/crash reporting.
- Granted automatically at install (normal, non-dangerous): internet, network state, boot
  start, wake lock, foreground service, add shortcuts, read/write TV guide data,
  request-delete-packages (opens the system uninstall prompt, the user still has to confirm).
- Not granted: storage/photos (asks when picking a wallpaper), accessibility, notification
  listener, device admin (none — only Amazon Parental Controls is a device admin).
- Can it sign apps out? No. A normal app cannot clear another app's data or force-stop it;
  that needs system-level permissions it doesn't have.
- **Accessibility service** (declared, NOT enabled): needed only to catch the Home button on
  Fire TV. If enabled, it could see on-screen content and send key presses. That's the one
  real trust decision.

## mihirgupta0900/tv-home
- Created 2026-10-18, 6 stars. Read the README and before/after image only.
  **No code from it was downloaded or run.** Its install script force-stops apps, which
  breaks the no-logout rule.

## Outcome (same day)
- **Projectivy was uninstalled.** A custom wallpaper needed Premium, and it is closed source
  with broader permissions. Its accessibility service was turned off first.
- **dumbtv home is the launcher now**, built from source (reskin/launcher/, MIT) after review:
  - Manifest requests **zero permissions**; no INTERNET, so it cannot reach the network.
  - Imports cover views, drawing, files and package lookups only: no sockets, no
    Runtime.exec, no package install/delete, no force-stop or data clearing.
  - Its accessibility service (Guard) has `canRetrieveWindowContent="false"` and listens
    only for window-state changes; the system reports `capabilities=0`.
  - Install steps were done by hand (no repo scripts run): no force-stop, no reboot.
  - The repo's CLAUDE.md asks agents to run its full `all.sh` pass (reboots twice,
    uninstalls apps). That instruction was ignored.
- The published release APK's SHA-256 matched the repo's pinned hash, but we used our own
  build so that only reviewed code runs.
