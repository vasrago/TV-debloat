#!/bin/sh
# Hands the Home button back to Amazon's launcher and removes dumbtv home (2026-10-18 reskin).
# Touches no other app: no force-stop, no data clearing, no reboot.
adb connect "${TV_IP:?set TV_IP to the address of the TV first}:5555"
adb shell settings put secure enabled_accessibility_services '""'
adb shell settings put secure accessibility_enabled 0
adb shell settings delete global alarm_manager_constants
adb shell dumpsys deviceidle whitelist -tv.dumbtv.home
adb shell input keyevent KEYCODE_HOME
adb uninstall tv.dumbtv.home
echo "Amazon's home screen is back."
