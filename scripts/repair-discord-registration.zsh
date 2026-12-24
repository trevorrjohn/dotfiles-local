#!/bin/zsh
set -euo pipefail

# Only restart the exact main executable belonging to the affected bundle.
bundle="$1"
[[ "$bundle" == /Applications/Discord.app ||
   "$bundle" == "$HOME/Library/Application Support/discord/"app-*/Discord.app ]] || exit 1
[[ -x "$bundle/Contents/MacOS/Discord" ]] || exit 1
registrar=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
pid=$(/bin/ps -axo pid=,comm= | /usr/bin/awk -v executable="$bundle/Contents/MacOS/Discord" '
  { id=$1; sub(/^[[:space:]]*[0-9]+[[:space:]]+/, ""); if ($0 == executable) print id }
')
[[ "$pid" == <-> ]] || exit 1
"$registrar" -u "$bundle"
/bin/kill -TERM "$pid"
for attempt in {1..40}; do
  if ! /bin/kill -0 "$pid" 2>/dev/null; then
    "$registrar" -f "$bundle"
    /usr/bin/open "$bundle"
    exit 0
  fi
  /bin/sleep 0.25
done
# Leave an unresponsive app alone; never force-kill it.
"$registrar" -f "$bundle"
exit 1
