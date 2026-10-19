#!/bin/sh
# Puts everything back after a Fire OS or Appstore update switched something on again.
# Safe to run any time. Usage: scripts/reapply.sh <tv-ip>
D=$(dirname "$0")
sh "$D/debloat.sh" "$1" && sh "$D/install-home.sh" "$1" && sh "$D/block-updates.sh" "$1"
