#!/bin/sh
# Stops Fire OS from updating itself in the background (an update can undo the debloat).
# Amazon protects the updater, so it can't be disabled; instead it's denied background runs.
# "Check for Updates" in Settings still works by hand. Usage: scripts/block-updates.sh <tv-ip> [--undo]
. "$(dirname "$0")/lib.sh"
if [ "${2:-}" = --undo ]; then mode=allow; sh_ pm enable com.amazon.tv.forcedotaupdater.v2 >/dev/null
else mode=ignore; sh_ pm disable-user --user 0 com.amazon.tv.forcedotaupdater.v2 >/dev/null; fi
for p in com.amazon.device.software.ota com.amazon.device.software.ota.override; do
  sh_ appops set "$p" RUN_ANY_IN_BACKGROUND $mode
  sh_ appops set "$p" RUN_IN_BACKGROUND $mode
done
[ $mode = ignore ] && echo "Automatic updates blocked." || echo "Automatic updates allowed again."
