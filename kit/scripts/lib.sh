# Shared by every script. Connects to the TV given as $1 (or $TV_IP) and defines helpers.
KIT=$(cd "$(dirname "$0")/.." && pwd)
TV=${1:-${TV_IP:-}}
[ -n "$TV" ] || { echo "usage: $0 <tv-ip>   (or export TV_IP=<tv-ip>)" >&2; exit 2; }
case $TV in *:*) ;; *) TV=$TV:5555 ;; esac
command -v adb >/dev/null || { echo "adb not found. Mac: brew install android-platform-tools" >&2; exit 1; }
adb connect "$TV" >/dev/null 2>&1 || true
state=$(adb -s "$TV" get-state 2>&1 || true)
if [ "$state" != device ]; then
  echo "Can't talk to $TV ($state)." >&2
  echo "Check: TV on, same Wi-Fi, ADB debugging on, and accept the 'Allow debugging?' prompt on the TV." >&2
  exit 1
fi
adb_() { adb -s "$TV" "$@"; }
sh_() { adb -s "$TV" shell "$@" </dev/null | tr -d '\r'; }
# Package names in packages.txt, without comments or blank lines.
packages() { sed -e 's/#.*//' -e 's/[[:space:]]//g' "$KIT/packages.txt" | grep -v '^$'; }
mkdir -p "$KIT/state"
