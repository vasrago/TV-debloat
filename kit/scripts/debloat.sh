#!/bin/sh
# Turns off the Amazon ad, tracking, shopping and tutorial packages in packages.txt.
# Disable only: nothing is uninstalled, and `scripts/undo.sh` turns them all back on.
# Skips packages this TV doesn't have. Remembers what it changed in state/disabled-by-kit.txt.
# Usage: scripts/debloat.sh <tv-ip>
. "$(dirname "$0")/lib.sh"
LOG=$KIT/state/disabled-by-kit.txt
touch "$LOG"
disabled=$(sh_ pm list packages -d | sed 's/^package://')
all=$(sh_ pm list packages | sed 's/^package://')
for p in $(packages); do
  printf '%s\n' "$all" | grep -qx "$p" || { echo "skip  $p (not on this TV)"; continue; }
  printf '%s\n' "$disabled" | grep -qx "$p" && { echo "ok    $p (already off)"; continue; }
  out=$(sh_ pm disable-user --user 0 "$p")
  case $out in
    *disabled-user*) echo "off   $p"; grep -qx "$p" "$LOG" || echo "$p" >> "$LOG" ;;
    *) echo "FAIL  $p: $out" ;;
  esac
done
echo "Done. Undo any one with: adb shell pm enable <package>"
