#!/bin/sh
# Lets Fire OS update itself automatically again (reverses the 2026-10-18 update block).
adb connect "${TV_IP:?set TV_IP to the address of the TV first}:5555"
adb shell pm enable com.amazon.tv.forcedotaupdater.v2
for p in com.amazon.device.software.ota com.amazon.device.software.ota.override; do
  adb shell appops set "$p" RUN_ANY_IN_BACKGROUND allow
  adb shell appops set "$p" RUN_IN_BACKGROUND allow
done
echo "Automatic system updates restored."
