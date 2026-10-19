#!/bin/sh
# Ad-blocking DNS (AdGuard) for the whole TV, or back to the router's DNS.
# Usage: scripts/dns.sh <tv-ip> on|off
. "$(dirname "$0")/lib.sh"
case ${2:-} in
  on)  sh_ settings put global private_dns_mode hostname
       sh_ settings put global private_dns_specifier dns.adguard-dns.com
       echo "AdGuard DNS on. If the TV ever loses internet, run: scripts/dns.sh $1 off" ;;
  off) sh_ settings put global private_dns_mode off
       sh_ settings delete global private_dns_specifier >/dev/null
       echo "Private DNS off: the TV uses the router's DNS again." ;;
  *)   echo "usage: $0 <tv-ip> on|off" >&2; exit 2 ;;
esac
