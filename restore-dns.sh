#!/bin/sh
# Fallback: restore the TV's original DNS behaviour (router DNS, as before 2026-09-02).
# Use this if the TV ever loses internet and you suspect AdGuard DNS.
# If adb is not connected yet: adb connect <tv-ip>:5555
adb shell settings put global private_dns_mode off
adb shell settings delete global private_dns_specifier
echo "Private DNS disabled - TV is back on the router's DNS."
