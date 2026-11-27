#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

SOURCE="$PWD/build/LightsMenubar.app"
DEST="/Applications/LightsMenubar.app"

if [[ ! -x "$SOURCE/Contents/MacOS/LightsMenubar" ]]; then
  echo "No built app found. Run menubar/build.sh first." >&2
  exit 1
fi

if pgrep -f '^/Applications/LightsMenubar\.app/Contents/MacOS/LightsMenubar([[:space:]]|$)' >/dev/null; then
  echo "Quit LightsMenubar before installing, then run this script again." >&2
  exit 1
fi

# Stage a complete copy before replacing the installed bundle. Replacing rather
# than merging avoids retaining obsolete resources from an earlier build.
STAGE="$(mktemp -d /Applications/.lights-install.XXXXXX)"
trap 'rm -rf "$STAGE"' EXIT
ditto "$SOURCE" "$STAGE/LightsMenubar.app"
codesign --verify --deep "$STAGE/LightsMenubar.app"

if [[ -e "$DEST" ]]; then
  mv "$DEST" "$STAGE/previous.app"
fi
if ! mv "$STAGE/LightsMenubar.app" "$DEST"; then
  if [[ -e "$STAGE/previous.app" ]]; then
    if ! mv "$STAGE/previous.app" "$DEST"; then
      trap - EXIT
      echo "Could not restore the previous app; it is preserved at $STAGE/previous.app" >&2
      exit 1
    fi
  fi
  exit 1
fi

echo "Installed $DEST"
echo "Launch with: open /Applications/LightsMenubar.app"
