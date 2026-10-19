#!/bin/sh
# Read-only look at the TV: model, Fire OS version, and what this kit has or hasn't changed.
# Changes nothing. Usage: scripts/check.sh <tv-ip>
. "$(dirname "$0")/lib.sh"
echo "Model:       $(sh_ getprop ro.product.manufacturer) $(sh_ getprop ro.product.model)"
echo "Fire OS:     $(sh_ getprop ro.build.version.name)"
echo "Android:     $(sh_ getprop ro.build.version.release) (SDK $(sh_ getprop ro.build.version.sdk))"
[ "$(sh_ getprop ro.product.manufacturer)" = Amazon ] || echo "WARNING: not an Amazon device. This kit is for Fire TV only."
echo
disabled=$(sh_ pm list packages -d | sed 's/^package://')
all=$(sh_ pm list packages | sed 's/^package://')
echo "Debloat list (packages.txt):"
packages | while read -r p; do
  if ! printf '%s\n' "$all" | grep -qx "$p"; then s="not on this TV"
  elif printf '%s\n' "$disabled" | grep -qx "$p"; then s="disabled"
  else s="ENABLED"; fi
  printf '  %-40s %s\n' "$p" "$s"
done
echo
printf 'Home screen installed:   '; printf '%s\n' "$all" | grep -qx tv.dumbtv.home && echo yes || echo no
printf 'Home-button helper:      '; sh_ settings get secure enabled_accessibility_services | grep -q tv.dumbtv.home.Guard && echo on || echo off
printf 'Ad-blocking DNS:         %s %s\n' "$(sh_ settings get global private_dns_mode)" "$(sh_ settings get global private_dns_specifier)"
printf 'Auto-update block:       '; sh_ appops get com.amazon.device.software.ota RUN_ANY_IN_BACKGROUND | grep -q ignore && echo on || echo off
printf 'Front window:            '; sh_ dumpsys window | grep -m1 mCurrentFocus | sed 's/.*{[^ ]* [^ ]* //; s/}$//'
