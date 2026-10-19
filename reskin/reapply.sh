#!/bin/sh
# Puts the reskin back after a Fire OS update or anything else switched it off.
# Safe to run any time: it only sets switches, never force-stops, clears data or reboots.
# Usage: reskin/reapply.sh [tv-ip]   (default: $TV_IP)
IP=${1:-${TV_IP:-}}
DIR=$(dirname "$0")
adb connect "${IP:?usage: reskin/reapply.sh <tv-ip>}:5555"
if ! adb shell pm list packages | grep -qx package:tv.dumbtv.home; then
  [ -f "$DIR/launcher/build/dumbtv-home.apk" ] || "$DIR/launcher/build.sh"
  adb install "$DIR/launcher/build/dumbtv-home.apk"
fi
adb shell dumpsys deviceidle whitelist +tv.dumbtv.home
adb shell settings put global alarm_manager_constants min_futurity=0
adb shell settings put secure enabled_accessibility_services tv.dumbtv.home/tv.dumbtv.home.Guard
adb shell settings put secure accessibility_enabled 1
adb push "$DIR/home.conf" /sdcard/Android/data/tv.dumbtv.home/files/home.conf
adb shell pm disable-user --user 0 com.amazon.tv.forcedotaupdater.v2
for p in com.amazon.device.software.ota com.amazon.device.software.ota.override; do
  adb shell appops set "$p" RUN_ANY_IN_BACKGROUND ignore
  adb shell appops set "$p" RUN_IN_BACKGROUND ignore
done
# Amazon updates can quietly re-enable debloated packages; disable the September list again.
while read -r p; do adb shell pm disable-user --user 0 "$p" </dev/null; done < "$DIR/../kapatilanlar.txt"
adb shell input keyevent KEYCODE_HOME
echo "Reskin re-applied."
