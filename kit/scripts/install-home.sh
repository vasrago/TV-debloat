#!/bin/sh
# Installs the Apple TV-style home screen and gives it the Home button.
# Builds the launcher from source if a JDK and Android SDK are available; otherwise uses
# launcher/prebuilt/dumbtv-home.apk. Pass --prebuilt to skip the build attempt.
# Pushes home.conf only if the TV has no settings yet, or with --conf (this overwrites
# changes made from the Options menu on the TV).
# Never force-stops, clears data or reboots. Usage: scripts/install-home.sh <tv-ip> [--prebuilt] [--conf]
. "$(dirname "$0")/lib.sh"
[ $# -gt 0 ] && shift
PREBUILT=0; CONF=0
for a in "$@"; do case $a in --prebuilt) PREBUILT=1 ;; --conf) CONF=1 ;; esac; done
PKG=tv.dumbtv.home
GUARD=$PKG/$PKG.Guard
REMOTE_CONF=/sdcard/Android/data/$PKG/files/home.conf

APK=$KIT/launcher/build/dumbtv-home.apk
if [ ! -f "$APK" ]; then
  if [ $PREBUILT = 0 ] && "$KIT/launcher/build.sh"; then :
  else
    APK=$KIT/launcher/prebuilt/dumbtv-home.apk
    echo "Using the prebuilt APK (sha256 $(shasum -a 256 "$APK" | cut -d' ' -f1))."
  fi
fi
if ! adb_ install -r "$APK"; then
  echo "Install failed. If it says UPDATE_INCOMPATIBLE, a copy signed with another key is on the TV:" >&2
  echo "  adb -s $TV uninstall $PKG   (removes only this home screen; no other app is touched)" >&2
  exit 1
fi

sh_ dumpsys deviceidle whitelist +$PKG >/dev/null
# Alarms normally fire 5 s late at the earliest; the Home switch needs them immediately.
cur=$(sh_ settings get global alarm_manager_constants)
[ "$cur" = null ] && cur=
cur=$(printf '%s' "$cur" | tr ',' '\n' | grep -v '^min_futurity=' | grep -v '^$' | paste -sd, -)
sh_ settings put global alarm_manager_constants "${cur:+$cur,}min_futurity=0"
# Add our Home-button helper, keeping any other accessibility services the TV already has.
cur=$(sh_ settings get secure enabled_accessibility_services)
[ "$cur" = null ] && cur=
cur=$(printf '%s' "$cur" | tr ':' '\n' | grep -vxF "$GUARD" | grep -v '^$' | paste -sd: -)
sh_ settings put secure enabled_accessibility_services '""'   # clearing first makes Android rebind it
sleep 1
sh_ settings put secure enabled_accessibility_services "${cur:+$cur:}$GUARD"
sh_ settings put secure accessibility_enabled 1

if [ $CONF = 1 ] || ! adb_ shell ls "$REMOTE_CONF" >/dev/null 2>&1; then
  adb_ push "$KIT/home.conf" "$REMOTE_CONF" >/dev/null && echo "Pushed home.conf."
fi
sh_ am start -n $PKG/.Home >/dev/null
sh_ input keyevent KEYCODE_HOME
echo "Home screen installed. Press Home on the remote to check it."
