#!/bin/sh
# Returns the TV to how it was: packages back on, Home button back to Amazon, updates
# allowed, router DNS. Removes only this kit's home screen app. Usage: scripts/undo.sh <tv-ip>
. "$(dirname "$0")/lib.sh"
PKG=tv.dumbtv.home
LOG=$KIT/state/disabled-by-kit.txt
if [ -s "$LOG" ]; then list=$(cat "$LOG"); else list=$(packages); fi
for p in $list; do sh_ pm enable "$p" 2>/dev/null | grep -q "new state" && echo "on    $p"; done
: > "$LOG"

cur=$(sh_ settings get secure enabled_accessibility_services)
[ "$cur" = null ] && cur=
cur=$(printf '%s' "$cur" | tr ':' '\n' | grep -vxF "$PKG/$PKG.Guard" | grep -v '^$' | paste -sd: -)
if [ -n "$cur" ]; then sh_ settings put secure enabled_accessibility_services "$cur"
else sh_ settings put secure enabled_accessibility_services '""'; sh_ settings put secure accessibility_enabled 0; fi
cur=$(sh_ settings get global alarm_manager_constants)
[ "$cur" = null ] && cur=
cur=$(printf '%s' "$cur" | tr ',' '\n' | grep -v '^min_futurity=' | grep -v '^$' | paste -sd, -)
if [ -n "$cur" ]; then sh_ settings put global alarm_manager_constants "$cur"
else sh_ settings delete global alarm_manager_constants >/dev/null; fi
sh_ dumpsys deviceidle whitelist -$PKG >/dev/null
sh_ input keyevent KEYCODE_HOME
adb_ uninstall $PKG >/dev/null 2>&1 && echo "Home screen removed."

sh "$(dirname "$0")/block-updates.sh" "$1" --undo
sh "$(dirname "$0")/dns.sh" "$1" off
echo "All undone. Amazon's home screen is back."
