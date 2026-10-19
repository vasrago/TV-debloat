#!/bin/sh
# Undoes EVERYTHING: the 2026-09-02 debloat and the 2026-10-18 reskin.
# Re-enables all 25 disabled packages, restores animation scales and DNS, then runs the
# reskin undo scripts.
# (Does not touch com.android.nfc / com.amazon.comms.starktachyon - those were
# already disabled before this session.)
adb connect "${TV_IP:?set TV_IP to the address of the TV first}:5555"
while read -r p; do adb shell pm enable "$p"; done < "$(dirname "$0")/kapatilanlar.txt"
adb shell settings put global window_animation_scale 1
adb shell settings put global transition_animation_scale 1
adb shell settings put global animator_duration_scale 1
adb shell settings put global private_dns_mode off
adb shell settings delete global private_dns_specifier

# 2026-10-18 reskin: Home button back to Amazon, launcher removed, auto-updates back on.
sh "$(dirname "$0")/reskin/undo-launcher.sh"
sh "$(dirname "$0")/reskin/undo-update-block.sh"
echo "All changes undone. Reboot the TV when convenient (unplug/replug is fine)."
